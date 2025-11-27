import 'package:hydrostride/models/user_model.dart';
import 'package:hydrostride/services/database_service.dart';

class UserService {
  final DatabaseService _dbService = DatabaseService();

  Future<UserModel?> getUser() async {
    final db = await _dbService.database;
    final result = await db.query('users', limit: 1);
    if (result.isEmpty) return null;
    return UserModel.fromJson(result.first);
  }

  Future<UserModel> saveUser(double weight) async {
    final db = await _dbService.database;
    final dailyWaterGoal = (weight * 35).round();
    final now = DateTime.now();
    
    final user = UserModel(
      weight: weight,
      dailyWaterGoal: dailyWaterGoal,
      createdAt: now,
      updatedAt: now,
    );

    final id = await db.insert('users', user.toJson());
    return user.copyWith(id: id);
  }

  Future<UserModel> updateUser(UserModel user) async {
    final db = await _dbService.database;
    final updatedUser = user.copyWith(updatedAt: DateTime.now());
    await db.update(
      'users',
      updatedUser.toJson(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
    return updatedUser;
  }
}
