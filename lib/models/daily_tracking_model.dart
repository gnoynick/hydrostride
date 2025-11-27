class DailyTrackingModel {
  final int? id;
  final int userId;
  final DateTime date;
  final int steps;
  final int waterIntake;
  final int caloriesBurned;
  final bool waterGoalMet;
  final int stepsGoal;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyTrackingModel({
    this.id,
    required this.userId,
    required this.date,
    required this.steps,
    required this.waterIntake,
    required this.caloriesBurned,
    required this.waterGoalMet,
    this.stepsGoal = 10000,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'date': date.toIso8601String().split('T')[0],
    'steps': steps,
    'water_intake': waterIntake,
    'calories_burned': caloriesBurned,
    'water_goal_met': waterGoalMet ? 1 : 0,
    'steps_goal': stepsGoal,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory DailyTrackingModel.fromJson(Map<String, dynamic> json) => DailyTrackingModel(
    id: json['id'] as int?,
    userId: json['user_id'] as int,
    date: DateTime.parse(json['date'] as String),
    steps: json['steps'] as int,
    waterIntake: json['water_intake'] as int,
    caloriesBurned: json['calories_burned'] as int,
    waterGoalMet: (json['water_goal_met'] as int) == 1,
    stepsGoal: json['steps_goal'] as int? ?? 10000,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  DailyTrackingModel copyWith({
    int? id,
    int? userId,
    DateTime? date,
    int? steps,
    int? waterIntake,
    int? caloriesBurned,
    bool? waterGoalMet,
    int? stepsGoal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => DailyTrackingModel(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    date: date ?? this.date,
    steps: steps ?? this.steps,
    waterIntake: waterIntake ?? this.waterIntake,
    caloriesBurned: caloriesBurned ?? this.caloriesBurned,
    waterGoalMet: waterGoalMet ?? this.waterGoalMet,
    stepsGoal: stepsGoal ?? this.stepsGoal,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
