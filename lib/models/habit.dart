class Habit {
  const Habit({
    this.id,
    required this.name,
    this.description,
    this.frequencyType = 'daily',
    this.weekdays,
    this.reminderTime,
    required this.createdDate,
    this.colorValue = 0xFF0F766E,
    this.iconCodePoint = 0xe646,
  });

  final int? id;
  final String name;
  final String? description;
  final String frequencyType;
  final List<int>? weekdays;
  final String? reminderTime;
  final String createdDate;
  final int colorValue;
  final int iconCodePoint;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'frequencyType': frequencyType,
    'weekdays': weekdays,
    'reminderTime': reminderTime,
    'createdDate': createdDate,
    'colorValue': colorValue,
    'iconCodePoint': iconCodePoint,
  };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'] as int?,
    name: json['name'] as String,
    description: json['description'] as String?,
    frequencyType: json['frequencyType'] as String? ?? 'daily',
    weekdays: (json['weekdays'] as List<dynamic>?)?.cast<int>(),
    reminderTime: json['reminderTime'] as String?,
    createdDate: json['createdDate'] as String,
    colorValue: json['colorValue'] as int? ?? 0xFF0F766E,
    iconCodePoint: json['iconCodePoint'] as int? ?? 0xe646,
  );
}
