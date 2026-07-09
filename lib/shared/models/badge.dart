class Badge {
  final String id;
  final String key;
  final String name;
  final String description;
  final String icon;
  final String category;
  final int targetValue;
  final int xpReward;
  final bool achieved;
  final int progress;
  final DateTime? achievedAt;

  const Badge({
    required this.id,
    required this.key,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.targetValue,
    required this.xpReward,
    this.achieved = false,
    this.progress = 0,
    this.achievedAt,
  });

  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      id: json['id'] as String,
      key: json['key'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      category: json['category'] as String,
      targetValue: (json['targetValue'] as num).toInt(),
      xpReward: (json['xpReward'] as num).toInt(),
      achieved: json['achieved'] == true,
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      achievedAt: json['achievedAt'] != null
          ? DateTime.parse(json['achievedAt'] as String)
          : null,
    );
  }

  double get progressPercent =>
      achieved ? 1.0 : targetValue > 0 ? progress / targetValue : 0;
}
