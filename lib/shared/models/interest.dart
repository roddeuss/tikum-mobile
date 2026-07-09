class Interest {
  final String id;
  final String name;
  final String slug;

  const Interest({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory Interest.fromJson(Map<String, dynamic> json) {
    return Interest(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Interest && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
