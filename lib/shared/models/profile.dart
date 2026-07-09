import 'interest.dart';

class Profile {
  final String id;
  final String userId;
  final String fullName;
  final String? avatarUrl;
  final String? city;
  final String? bio;
  final List<Interest> interests;
  final int memberCount;

  const Profile({
    required this.id,
    required this.userId,
    required this.fullName,
    this.avatarUrl,
    this.city,
    this.bio,
    this.interests = const [],
    this.memberCount = 0,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      userId: json['userId'] as String,
      fullName: json['fullName'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      city: json['city'] as String?,
      bio: json['bio'] as String?,
      interests: (json['interests'] as List<dynamic>?)
              ?.map((i) => Interest.fromJson(i as Map<String, dynamic>))
              .toList() ??
          [],
      memberCount: (json['memberCount'] as num?)?.toInt() ?? 0,
    );
  }

  Profile copyWith({
    String? fullName,
    String? avatarUrl,
    String? city,
    String? bio,
    List<Interest>? interests,
  }) {
    return Profile(
      id: id,
      userId: userId,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
    );
  }
}
