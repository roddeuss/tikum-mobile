class GalleryPhoto {
  final String id;
  final String groupId;
  final String userId;
  final String imageUrl;
  final String? caption;
  final DateTime createdAt;
  final String? userName;
  final String? userAvatarUrl;

  const GalleryPhoto({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.imageUrl,
    this.caption,
    required this.createdAt,
    this.userName,
    this.userAvatarUrl,
  });

  factory GalleryPhoto.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    final profile = user?['profile'] as Map<String, dynamic>?;
    return GalleryPhoto(
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      userId: json['userId'] as String,
      imageUrl: json['imageUrl'] as String,
      caption: json['caption'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      userName: profile?['fullName'] as String?,
      userAvatarUrl: profile?['avatarUrl'] as String?,
    );
  }
}
