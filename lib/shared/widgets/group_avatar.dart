import 'package:flutter/material.dart';

class GroupAvatar extends StatelessWidget {
  final String title;
  final String? avatarUrl;
  final double radius;

  const GroupAvatar({
    super.key,
    required this.title,
    this.avatarUrl,
    this.radius = 28,
  });

  static final List<Color> _colors = [
    const Color(0xFF2F7D5C),
    const Color(0xFFF4A261),
    const Color(0xFF3A86FF),
    const Color(0xFFE76F51),
    const Color(0xFF8338EC),
    const Color(0xFFFB5607),
    const Color(0xFF06D6A0),
    const Color(0xFF118AB2),
  ];

  String get _initial {
    final words = title.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return title.isNotEmpty ? title[0].toUpperCase() : '?';
  }

  Color get _color {
    var hash = 0;
    for (var i = 0; i < title.length; i++) {
      hash = title.codeUnitAt(i) + ((hash << 5) - hash);
    }
    return _colors[hash.abs() % _colors.length];
  }

  @override
  Widget build(BuildContext context) {
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: NetworkImage(avatarUrl!),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: _color,
      child: Text(
        _initial,
        style: TextStyle(
          fontSize: radius * 0.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}
