import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class StepCounterService {
  Stream<StepCount>? _stepCountStream;
  int _initialSteps = 0;
  int _currentSteps = 0;
  bool _isInitialized = false;

  Future<bool> requestPermission() async {
    if (await Permission.activityRecognition.isGranted) {
      return true;
    }
    final status = await Permission.activityRecognition.request();
    return status.isGranted;
  }

  Stream<int> initStepCounter() async* {
    if (!_isInitialized) {
      final hasPermission = await requestPermission();
      if (!hasPermission) {
        yield* Stream.value(0);
        return;
      }
      _isInitialized = true;
    }

    _stepCountStream = Pedometer.stepCountStream;
    
    await for (var event in _stepCountStream!) {
      if (_initialSteps == 0) {
        _initialSteps = event.steps;
      }
      _currentSteps = event.steps - _initialSteps;
      yield _currentSteps;
    }
  }

  void resetDailySteps() {
    _initialSteps = _currentSteps + _initialSteps;
    _currentSteps = 0;
  }

  int calculateCalories(int steps, double weight, {String activity = 'walking'}) {
    // Support only walking and running per requirements; default to walking
    final Map<String, double> multipliers = {
      'walking': 0.04,
      'running': 0.08,
    };
    final type = (activity == 'running') ? 'running' : 'walking';
    final m = multipliers[type] ?? 0.04;
    return (steps * m * (weight / 70)).round();
  }
}
