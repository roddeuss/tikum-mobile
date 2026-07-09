import 'interest.dart';

class GroupHost {
  final String id;
  final String? email;
  final String? fullName;
  final String? avatarUrl;

  const GroupHost({
    required this.id,
    this.email,
    this.fullName,
    this.avatarUrl,
  });

  factory GroupHost.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    return GroupHost(
      id: json['id'] as String,
      email: json['email'] as String?,
      fullName: profile?['fullName'] as String?,
      avatarUrl: profile?['avatarUrl'] as String?,
    );
  }
}

class Group {
  final String id;
  final String hostId;
  final String title;
  final String? description;
  final String categoryId;
  final DateTime startAt;
  final String? locationName;
  final double? latitude;
  final double? longitude;
  final int quota;
  final String? difficulty;
  final bool requiresApproval;
  final String? bannerUrl;
  final String status;
  final int memberCount;
  final bool isMember;
  final Interest? category;
  final GroupHost? host;
  final String? lastMessage;
  final String? lastMessageTime;
  final String? lastMessageSenderName;

  const Group({
    required this.id,
    required this.hostId,
    required this.title,
    this.description,
    required this.categoryId,
    required this.startAt,
    this.locationName,
    this.latitude,
    this.longitude,
    required this.quota,
    this.difficulty,
    this.requiresApproval = false,
    this.bannerUrl,
    required this.status,
    this.memberCount = 0,
    this.isMember = false,
    this.category,
    this.host,
    this.lastMessage,
    this.lastMessageTime,
    this.lastMessageSenderName,
  });

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'] as String,
      hostId: json['hostId'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      categoryId: json['categoryId'] as String,
      startAt: DateTime.parse(json['startAt'] as String),
      locationName: json['locationName'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      quota: (json['quota'] as num).toInt(),
      difficulty: json['difficulty'] as String?,
      requiresApproval: json['requiresApproval'] == true,
      bannerUrl: json['bannerUrl'] as String?,
      status: json['status'] as String,
      memberCount: (json['memberCount'] as num?)?.toInt() ?? 0,
      isMember: json['isMember'] == true,
      category: json['category'] != null
          ? Interest.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      host: json['host'] != null
          ? GroupHost.fromJson(json['host'] as Map<String, dynamic>)
          : null,
      lastMessage: json['lastMessage'] as String?,
      lastMessageTime: json['lastMessageTime'] as String?,
      lastMessageSenderName: json['lastMessageSenderName'] as String?,
    );
  }

  int get slotsLeft => quota - memberCount;
  bool get isFull => status == 'full' || slotsLeft <= 0;
  bool get isOpen => status == 'open';
  bool get hasLocation => latitude != null && longitude != null;
}
