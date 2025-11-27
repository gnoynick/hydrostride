import 'package:hydrostride/models/daily_tracking_model.dart';
import 'package:hydrostride/services/database_service.dart';

class TrackingService {
  final DatabaseService _dbService = DatabaseService();

  Future<DailyTrackingModel?> getTrackingForDate(int userId, DateTime date) async {
    final db = await _dbService.database;
    final dateStr = date.toIso8601String().split('T')[0];
    final result = await db.query(
      'daily_tracking',
      where: 'user_id = ? AND date = ?',
      whereArgs: [userId, dateStr],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return DailyTrackingModel.fromJson(result.first);
  }

  Future<DailyTrackingModel> createOrUpdateTracking(DailyTrackingModel tracking) async {
    final db = await _dbService.database;
    final dateStr = tracking.date.toIso8601String().split('T')[0];
    
    final existing = await db.query(
      'daily_tracking',
      where: 'user_id = ? AND date = ?',
      whereArgs: [tracking.userId, dateStr],
      limit: 1,
    );

    final now = DateTime.now();
    if (existing.isEmpty) {
      final newTracking = tracking.copyWith(createdAt: now, updatedAt: now);
      final id = await db.insert('daily_tracking', newTracking.toJson());
      return newTracking.copyWith(id: id);
    } else {
      final updatedTracking = tracking.copyWith(
        id: existing.first['id'] as int,
        updatedAt: now,
      );
      await db.update(
        'daily_tracking',
        updatedTracking.toJson(),
        where: 'id = ?',
        whereArgs: [updatedTracking.id],
      );
      return updatedTracking;
    }
  }

  Future<void> addWaterIntake(int userId, DateTime date, int amount) async {
    final existing = await getTrackingForDate(userId, date);
    if (existing == null) {
      await createOrUpdateTracking(DailyTrackingModel(
        userId: userId,
        date: date,
        steps: 0,
        waterIntake: amount,
        caloriesBurned: 0,
        waterGoalMet: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    } else {
      await createOrUpdateTracking(existing.copyWith(
        waterIntake: existing.waterIntake + amount,
      ));
    }
  }

  Future<void> updateSteps(int userId, DateTime date, int steps, int calories) async {
    final existing = await getTrackingForDate(userId, date);
    if (existing == null) {
      await createOrUpdateTracking(DailyTrackingModel(
        userId: userId,
        date: date,
        steps: steps,
        waterIntake: 0,
        caloriesBurned: calories,
        waterGoalMet: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    } else {
      await createOrUpdateTracking(existing.copyWith(
        steps: steps,
        caloriesBurned: calories,
      ));
    }
  }

  Future<List<DailyTrackingModel>> getTrackingHistory(int userId, int days) async {
    final db = await _dbService.database;
    final result = await db.query(
      'daily_tracking',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
      limit: days,
    );
    return result.map((json) => DailyTrackingModel.fromJson(json)).toList();
  }
}
