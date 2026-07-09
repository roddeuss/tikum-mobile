import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/group.dart';

class GroupCard extends StatelessWidget {
  final Group group;

  const GroupCard({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEE, dd MMM', 'id_ID');
    final timeFormat = DateFormat('HH:mm', 'id_ID');

    return GestureDetector(
      onTap: () => context.push('/groups/${group.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: category chip + status + difficulty
            Row(
              children: [
                _chip(group.category?.name ?? '', AppColors.surfaceSoft, AppColors.primary),
                if (group.difficulty != null) ...[
                  const SizedBox(width: 6),
                  _difficultyChip(group.difficulty!),
                ],
                const Spacer(),
                _statusBadge(group),
              ],
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              group.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.3, letterSpacing: -0.01),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            // Description (if any)
            if (group.description != null && group.description!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(group.description!, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],

            const SizedBox(height: 12),

            // Info row: date + time
            Row(children: [
              Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textSecondary.withAlpha(180)),
              const SizedBox(width: 6),
              Text('$dateFormat, ${timeFormat.format(group.startAt)}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ]),
            const SizedBox(height: 4),

            // Meeting point or district
            if (group.locationName != null) ...[
              Row(children: [
                Icon(Icons.place_outlined, size: 14, color: AppColors.textSecondary.withAlpha(180)),
                const SizedBox(width: 6),
                Expanded(child: Text(group.locationName!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
              ]),
              const SizedBox(height: 4),
            ],

            // Bottom row: host avatar + name + slot info
            const SizedBox(height: 4),
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.surfaceSoft,
                  backgroundImage: group.host?.avatarUrl != null ? NetworkImage(group.host!.avatarUrl!) : null,
                  child: group.host?.avatarUrl == null
                      ? Text(group.host?.fullName?.isNotEmpty == true ? group.host!.fullName![0].toUpperCase() : '?',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary))
                      : null,
                ),
                const SizedBox(width: 8),
                Text(group.host?.fullName ?? 'Host', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                const Spacer(),
                _slotBadge(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _slotBadge() {
    final left = group.slotsLeft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: left <= 2 ? AppColors.danger.withAlpha(15) : AppColors.success.withAlpha(15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$left slot',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: left <= 2 ? AppColors.danger : AppColors.success),
      ),
    );
  }

  Widget _chip(String label, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
    );
  }

  Widget _difficultyChip(String difficulty) {
    Color color;
    switch (difficulty.toLowerCase()) {
      case 'hard': color = AppColors.danger; break;
      case 'medium': color = AppColors.warning; break;
      default: color = AppColors.success;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(20)),
      child: Text(difficulty[0].toUpperCase() + difficulty.substring(1), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _statusBadge(Group group) {
    String label; Color color;
    if (group.isFull) { label = 'Penuh'; color = AppColors.danger; }
    else if (group.status == 'completed') { label = 'Selesai'; color = AppColors.success; }
    else if (group.status == 'cancelled') { label = 'Batal'; color = AppColors.textSecondary; }
    else { label = 'Open'; color = AppColors.primary; }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.05, color: color)),
    );
  }
}
