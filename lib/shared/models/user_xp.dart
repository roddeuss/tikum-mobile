class UserXp {
  final String id;
  final String userId;
  final int totalXp;
  final int level;
  final int xpToNextLevel;
  final int currentLevelProgress;

  const UserXp({
    required this.id,
    required this.userId,
    required this.totalXp,
    required this.level,
    required this.xpToNextLevel,
    required this.currentLevelProgress,
  });

  factory UserXp.fromJson(Map<String, dynamic> json) {
    final xp = (json['totalXp'] as num).toInt();
    final lvl = (json['level'] as num).toInt();
    final nextLvlXp = lvl * 100;
    return UserXp(
      id: json['id'] as String,
      userId: json['userId'] as String,
      totalXp: xp,
      level: lvl,
      xpToNextLevel: nextLvlXp,
      currentLevelProgress: xp % nextLvlXp,
    );
  }
}
