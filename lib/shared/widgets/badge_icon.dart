import 'package:flutter/material.dart' hide Badge;
import '../models/badge.dart';

class BadgeIcon extends StatelessWidget {
  final Badge badge;
  final double size;
  const BadgeIcon({super.key, required this.badge, this.size = 40});

  IconData _iconFor(String key) {
    switch (key) {
      case 'verified':
        return Icons.verified;
      case 'star':
        return Icons.star;
      case 'diamond':
        return Icons.diamond;
      case 'explore':
        return Icons.explore;
      case 'calendar':
        return Icons.calendar_month;
      case 'rate_review':
        return Icons.rate_review;
      case 'favorite':
        return Icons.favorite;
      case 'people':
        return Icons.people;
      default:
        return Icons.emoji_events;
    }
  }

  @override
  Widget build(BuildContext context) {
    final achieved = badge.achieved;
    return Tooltip(
      message: '${badge.name}\n${badge.description}',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: achieved
              ? const Color(0xFF2F7D5C)
              : const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(size * 0.25),
        ),
        child: Icon(
          _iconFor(badge.key),
          color: achieved ? Colors.white : const Color(0xFF94A3B8),
          size: size * 0.55,
        ),
      ),
    );
  }
}
