import 'package:flutter/material.dart';
import 'package:hydrostride/models/user_model.dart';
import 'package:hydrostride/models/daily_tracking_model.dart';
import 'package:hydrostride/services/user_service.dart';
import 'package:hydrostride/services/tracking_service.dart';
import 'package:hydrostride/services/step_counter_service.dart';
import 'package:intl/intl.dart';
import 'package:hydrostride/services/settings_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final UserService _userService = UserService();
  final TrackingService _trackingService = TrackingService();
  final StepCounterService _stepService = StepCounterService();
  final SettingsService _settings = SettingsService();
  
  UserModel? _user;
  DailyTrackingModel? _todayTracking;
  DateTime _selectedDate = DateTime.now();
  int _currentSteps = 0;
  bool _isLoading = true;
  String _activity = 'walking';
  int _waterIncrement = 250;
  DateTime? _lastStepUpdateDate;

  @override
  void initState() {
    super.initState();
    _loadData();
    _initStepCounter();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      _user = await _userService.getUser();
      if (_user != null) {
        _todayTracking = await _trackingService.getTrackingForDate(_user!.id!, _selectedDate);
        if (_todayTracking == null) {
          _todayTracking = DailyTrackingModel(
            userId: _user!.id!,
            date: _selectedDate,
            steps: 0,
            waterIntake: 0,
            caloriesBurned: 0,
            waterGoalMet: false,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }
        // Load and apply settings
        final stepGoal = await _settings.getStepGoal();
        final inc = await _settings.getWaterIncrement();
        final act = await _settings.getActivity();
        _waterIncrement = inc;
        _activity = act;
        if (_todayTracking!.stepsGoal != stepGoal) {
          _todayTracking = _todayTracking!.copyWith(stepsGoal: stepGoal);
          await _trackingService.createOrUpdateTracking(_todayTracking!);
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _initStepCounter() async {
    _stepService.initStepCounter().listen((steps) {
      if (_user != null && mounted) {
        // Handle day rollover: when calendar date crosses midnight, reset baseline
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final last = _lastStepUpdateDate == null
            ? today
            : DateTime(_lastStepUpdateDate!.year, _lastStepUpdateDate!.month, _lastStepUpdateDate!.day);

        int stepsToUse = steps;
        if (last.isBefore(today)) {
          // New day detected – reset internal baseline and start from zero
          _stepService.resetDailySteps();
          stepsToUse = 0;
        }
        _lastStepUpdateDate = now;

        setState(() => _currentSteps = stepsToUse);
        final calories = _stepService.calculateCalories(stepsToUse, _user!.weight, activity: _activity);
        _trackingService.updateSteps(_user!.id!, now, stepsToUse, calories);
        _loadData();
      }
    });
  }

  Future<void> _addWater() async {
    if (_user == null) return;
    await _trackingService.addWaterIntake(_user!.id!, _selectedDate, _waterIncrement);
    _loadData();
  }

  Future<void> _changeDate(DateTime date) async {
    setState(() => _selectedDate = date);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_user == null) {
      return const Center(child: Text('No user data found'));
    }

    final isSelectedToday = DateTime.now().year == _selectedDate.year &&
        DateTime.now().month == _selectedDate.month &&
        DateTime.now().day == _selectedDate.day;
    final displayedSteps = isSelectedToday ? _currentSteps : (_todayTracking?.steps ?? 0);
    final displayedCalories = _stepService.calculateCalories(displayedSteps, _user!.weight, activity: _activity);
    final waterProgress = (_todayTracking!.waterIntake / _user!.dailyWaterGoal).clamp(0.0, 1.0);
    final stepsProgress = (displayedSteps / _todayTracking!.stepsGoal).clamp(0.0, 1.0);

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalendarStrip(
            selectedDate: _selectedDate,
            minDate: _user!.createdAt,
            maxDate: DateTime.now(),
            onDateSelected: _changeDate,
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, MMM d').format(_selectedDate),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ActivityPicker(
                  activity: _activity,
                  onChanged: (value) async {
                    setState(() => _activity = value);
                    await _settings.setActivity(value);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StepsCard(
                        steps: displayedSteps,
                        goal: _todayTracking!.stepsGoal,
                        progress: stepsProgress,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CaloriesCard(
                        calories: displayedCalories,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                WaterCard(
                  currentIntake: _todayTracking!.waterIntake,
                  goal: _user!.dailyWaterGoal,
                  progress: waterProgress,
                  onAddWater: _addWater,
                  increment: _waterIncrement,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class CalendarStrip extends StatefulWidget {
  final DateTime selectedDate;
  final DateTime minDate;
  final DateTime maxDate;
  final Function(DateTime) onDateSelected;

  const CalendarStrip({
    super.key,
    required this.selectedDate,
    required this.minDate,
    required this.maxDate,
    required this.onDateSelected,
  });

  @override
  State<CalendarStrip> createState() => _CalendarStripState();
}

class _CalendarStripState extends State<CalendarStrip> {
  late DateTime _weekStart;
  late DateTime _weekEnd;

  @override
  void initState() {
    super.initState();
    _computeWeek(widget.selectedDate);
  }

  @override
  void didUpdateWidget(covariant CalendarStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameDate(oldWidget.selectedDate, widget.selectedDate)) {
      _computeWeek(widget.selectedDate);
    }
  }

  bool isSameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  void _computeWeek(DateTime anchor) {
    final weekday = anchor.weekday; // 1 = Mon, 7 = Sun
    _weekStart = DateTime(anchor.year, anchor.month, anchor.day).subtract(Duration(days: weekday - 1));
    _weekEnd = _weekStart.add(const Duration(days: 6));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  final prevWeek = _weekStart.subtract(const Duration(days: 7));
                  if (prevWeek.isBefore(DateTime(widget.minDate.year, widget.minDate.month, widget.minDate.day))) return;
                  _computeWeek(prevWeek);
                },
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${DateFormat('MMM d').format(_weekStart)} - ${DateFormat('MMM d').format(_weekEnd)}',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              IconButton(
                onPressed: () {
                  final nextWeek = _weekStart.add(const Duration(days: 7));
                  if (nextWeek.isAfter(DateTime(widget.maxDate.year, widget.maxDate.month, widget.maxDate.day))) return;
                  _computeWeek(nextWeek);
                },
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 96,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: 7,
            itemBuilder: (context, index) {
              final date = _weekStart.add(Duration(days: index));
              final isSelected = isSameDate(date, widget.selectedDate);
              final beforeMin = date.isBefore(DateTime(widget.minDate.year, widget.minDate.month, widget.minDate.day));
              final afterMax = date.isAfter(DateTime(widget.maxDate.year, widget.maxDate.month, widget.maxDate.day));
              final disabled = beforeMin || afterMax;
              final screenWidth = MediaQuery.of(context).size.width;
              final itemWidth = (screenWidth - 32 - 12 * 6) / 7; // padding + gaps
              final clampedWidth = itemWidth.clamp(44.0, 64.0);

              return GestureDetector(
                onTap: disabled ? null : () => widget.onDateSelected(date),
                child: Opacity(
                  opacity: disabled ? 0.35 : 1.0,
                  child: Container(
                    width: clampedWidth,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? accent : theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('EEE').format(date),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isSelected ? Colors.white : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('d').format(date),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class WaterCard extends StatelessWidget {
  final int currentIntake;
  final int goal;
  final double progress;
  final VoidCallback onAddWater;
  final int increment;

  const WaterCard({
    super.key,
    required this.currentIntake,
    required this.goal,
    required this.progress,
    required this.onAddWater,
    required this.increment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final waterColor = isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
            ? [const Color(0xFF00515E), const Color(0xFF26C6DA)]
            : [const Color(0xFF00BCD4), const Color(0xFF80DEEA)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.water_drop, color: Colors.white, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Water Intake',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$currentIntake / $goal ml',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: CircularProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        strokeWidth: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.3),
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                    Text(
                      '${(progress * 100).clamp(0, 100).toInt()}%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: onAddWater,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: waterColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: waterColor),
                  const SizedBox(width: 8),
                  Text(
                    'Add ${increment}ml',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: waterColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StepsCard extends StatelessWidget {
  final int steps;
  final int goal;
  final double progress;

  const StepsCard({
    super.key,
    required this.steps,
    required this.goal,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activityColor = isDark ? const Color(0xFFFF8A65) : const Color(0xFFFF6F42);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.directions_walk, color: activityColor, size: 32),
          const SizedBox(height: 12),
          Text(
            'Steps',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$steps',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: activityColor,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: activityColor.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(activityColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Goal: $goal',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class CaloriesCard extends StatelessWidget {
  final int calories;

  const CaloriesCard({
    super.key,
    required this.calories,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? const Color(0xFFB388FF) : const Color(0xFF7C4DFF);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.local_fire_department, color: accentColor, size: 32),
          const SizedBox(height: 12),
          Text(
            'Calories',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$calories',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'kcal burned',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityPicker extends StatelessWidget {
  final String activity;
  final ValueChanged<String> onChanged;

  const ActivityPicker({
    super.key,
    required this.activity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFFFF8A65) : const Color(0xFFFF6F42);

    final options = [
      ('walking', Icons.directions_walk, 'Walking'),
      ('running', Icons.directions_run, 'Running'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((opt) {
          final selected = activity == opt.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              selected: selected,
              onSelected: (_) => onChanged(opt.$1),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(opt.$2, size: 18, color: selected ? accent : theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                  const SizedBox(width: 6),
                  Text(opt.$3),
                ],
              ),
              selectedColor: accent.withValues(alpha: 0.15),
              labelStyle: theme.textTheme.labelLarge?.copyWith(
                color: selected ? accent : theme.colorScheme.onSurface,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
