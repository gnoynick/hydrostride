class UserModel {
  final int? id;
  final double weight;
  final int dailyWaterGoal;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    this.id,
    required this.weight,
    required this.dailyWaterGoal,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'weight': weight,
    'daily_water_goal': dailyWaterGoal,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as int?,
    weight: json['weight'] as double,
    dailyWaterGoal: json['daily_water_goal'] as int,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  UserModel copyWith({
    int? id,
    double? weight,
    int? dailyWaterGoal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserModel(
    id: id ?? this.id,
    weight: weight ?? this.weight,
    dailyWaterGoal: dailyWaterGoal ?? this.dailyWaterGoal,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
