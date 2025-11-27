import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:hydrostride/services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settings = SettingsService();
  bool _notificationsEnabled = false;
  int _stepGoal = 10000;
  int _waterIncrement = 250;

  final List<int> _waterOptions = const [150, 200, 250, 300, 350, 500];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final n = await _settings.getNotificationsEnabled();
    final g = await _settings.getStepGoal();
    final w = await _settings.getWaterIncrement();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = n;
      _stepGoal = g;
      _waterIncrement = w;
      _loading = false;
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    if (value) {
      // Ask for notification permission where applicable
      final status = await Permission.notification.request();
      if (!status.isGranted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification permission denied')),
        );
        value = false;
      }
    }
    setState(() => _notificationsEnabled = value);
    await _settings.setNotificationsEnabled(value);
  }

  Future<void> _saveStepGoal(int goal) async {
    setState(() => _stepGoal = goal);
    await _settings.setStepGoal(goal);
  }

  Future<void> _saveWaterIncrement(int inc) async {
    setState(() => _waterIncrement = inc);
    await _settings.setWaterIncrement(inc);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4);

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Settings', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.notifications_active, color: accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notifications', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                      Text('Enable hydration reminders', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                Switch(
                  value: _notificationsEnabled,
                  onChanged: _toggleNotifications,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.flag, color: isDark ? const Color(0xFFFF8A65) : const Color(0xFFFF6F42)),
                    const SizedBox(width: 12),
                    Text('Daily Step Goal', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        final next = (_stepGoal - 500).clamp(1000, 50000);
                        _saveStepGoal(next);
                      },
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Expanded(
                      child: Slider(
                        value: _stepGoal.toDouble(),
                        onChanged: (v) => _saveStepGoal(v.round()),
                        min: 1000,
                        max: 50000,
                        divisions: 98,
                        label: '$_stepGoal',
                        activeColor: isDark ? const Color(0xFFFF8A65) : const Color(0xFFFF6F42),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        final next = (_stepGoal + 500).clamp(1000, 50000);
                        _saveStepGoal(next);
                      },
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('$_stepGoal steps/day', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.water_drop, color: accent),
                    const SizedBox(width: 12),
                    Text('Water Button Amount', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _waterOptions.map((ml) {
                    final selected = _waterIncrement == ml;
                    return ChoiceChip(
                      label: Text('${ml}ml'),
                      selected: selected,
                      onSelected: (_) => _saveWaterIncrement(ml),
                      selectedColor: accent.withValues(alpha: 0.15),
                      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: selected ? accent : Theme.of(context).colorScheme.onSurface,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        ),
      ),
    );
  }
}
