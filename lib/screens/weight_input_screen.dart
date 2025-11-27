import 'package:flutter/material.dart';
import 'package:hydrostride/services/user_service.dart';
import 'package:hydrostride/screens/main_screen.dart';

class WeightInputScreen extends StatefulWidget {
  const WeightInputScreen({super.key});

  @override
  State<WeightInputScreen> createState() => _WeightInputScreenState();
}

class _WeightInputScreenState extends State<WeightInputScreen> {
  final UserService _userService = UserService();
  int _selectedWeight = 70;
  bool _isLoading = false;

  Future<void> _saveWeight() async {
    setState(() => _isLoading = true);
    try {
      await _userService.saveUser(_selectedWeight.toDouble());
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark 
              ? [const Color(0xFF1A1A1A), const Color(0xFF00515E)]
              : [const Color(0xFFE0F7FA), const Color(0xFFFFFFFF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.water_drop,
                  size: 80,
                  color: isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4),
                ),
                const SizedBox(height: 24),
                Text(
                  'Welcome to\nCorse Tracker',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Track your hydration and activity',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 60),
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'What\'s your weight?',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'We\'ll calculate your daily water goal',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        height: 200,
                        child: Stack(
                          children: [
                            ListWheelScrollView.useDelegate(
                              itemExtent: 60,
                              diameterRatio: 1.5,
                              perspective: 0.003,
                              physics: const FixedExtentScrollPhysics(),
                              onSelectedItemChanged: (index) {
                                setState(() => _selectedWeight = index + 30);
                              },
                              childDelegate: ListWheelChildBuilderDelegate(
                                childCount: 171,
                                builder: (context, index) {
                                  final weight = index + 30;
                                  final isSelected = weight == _selectedWeight;
                                  return Center(
                                    child: Text(
                                      '$weight',
                                      style: theme.textTheme.displaySmall?.copyWith(
                                        fontSize: isSelected ? 48 : 32,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                        color: isSelected 
                                          ? (isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4))
                                          : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Center(
                              child: Container(
                                width: double.infinity,
                                height: 60,
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(color: (isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4)).withValues(alpha: 0.3)),
                                    bottom: BorderSide(color: (isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4)).withValues(alpha: 0.3)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'kg',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: (isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4)).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 20,
                              color: isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Daily goal: ${(_selectedWeight * 35)} ml',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveWeight,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF26C6DA) : const Color(0xFF00BCD4),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Get Started',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
