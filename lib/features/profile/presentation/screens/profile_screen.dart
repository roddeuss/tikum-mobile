import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/models/badge.dart';
import '../../../../shared/models/user_xp.dart';
import '../../../../shared/widgets/badge_icon.dart';
import '../../../../shared/widgets/tikum_logo.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/interest_chip_selector.dart';

class _ReviewsSection extends StatefulWidget {
  final String userId;
  const _ReviewsSection({required this.userId});
  @override
  State<_ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<_ReviewsSection> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final res = await ApiClient.instance.dio.get('/reviews/user/${widget.userId}');
      if (mounted) setState(() { _data = res.data['data'] as Map<String, dynamic>; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox(height: 40, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
    if (_data == null) return const SizedBox.shrink();

    final reviews = (_data!['reviews'] as List?) ?? [];
    final avg = _data!['averageRating'] as num? ?? 0;
    final total = _data!['totalReviews'] as int? ?? 0;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 20),
      Row(children: [const Text('Rating & Review', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)), const Spacer(), Text('$total review', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))]),
      const SizedBox(height: 8),
      if (total > 0) ...[
        Row(children: [
          Text(avg.toStringAsFixed(1), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: List.generate(5, (i) => Icon(i < avg.round() ? Icons.star : Icons.star_border, size: 16, color: AppColors.secondary))), const SizedBox(height: 2), Text('dari $total review', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))]),
        ]),
        const SizedBox(height: 10),
        ...reviews.take(5).map((r) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 14, backgroundColor: AppColors.surfaceSoft, child: Text(((r['reviewer']?['profile']?['fullName'] as String?) ?? '?')[0].toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary))),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Text(r['reviewer']?['profile']?['fullName'] ?? 'User', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)), const Spacer(), ...List.generate((r['rating'] as int? ?? 0), (_) => const Icon(Icons.star, size: 12, color: AppColors.secondary))]),
            if ((r['comment'] as String?)?.isNotEmpty == true) Text(r['comment'] as String, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ])),
        ]))),
      ] else ...[
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surfaceSoft, borderRadius: BorderRadius.circular(12)), child: Row(children: [Icon(Icons.star_outline, size: 20, color: AppColors.textSecondary.withAlpha(100)), const SizedBox(width: 8), const Text('Belum ada review', style: TextStyle(fontSize: 13, color: AppColors.textSecondary))])),
      ],
    ]);
  }
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  List<Badge> _badges = [];
  UserXp? _userXp;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(profileProvider.notifier).fetchProfile());
    _loadBadges();
    _loadXp();
  }

  Future<void> _loadBadges() async {
    try {
      final res = await ApiClient.instance.dio.get('/badges');
      final list =
          (res.data['data'] as List).map((j) => Badge.fromJson(j)).toList();
      if (mounted) setState(() => _badges = list);
    } catch (_) {}
  }

  Future<void> _loadXp() async {
    try {
      final res = await ApiClient.instance.dio.get('/badges/xp');
      if (res.data['data'] != null) {
        if (mounted) setState(() => _userXp = UserXp.fromJson(res.data['data']));
      }
    } catch (_) {}
  }

  Future<void> _openInterests() async {
    final p = ref.read(profileProvider).profile;
    if (p == null) return;
    await showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: AppColors.surface, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => InterestChipSelector(selected: p.interests));
    ref.read(profileProvider.notifier).fetchProfile();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);
    final p = state.profile;

    if (state.status == ProfileStatus.loading && p == null) return Scaffold(appBar: AppBar(title: const TikumWordmark()), body: const Center(child: CircularProgressIndicator()));
    if (p == null) return Scaffold(appBar: AppBar(title: const TikumWordmark()), body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.error_outline, size: 48, color: AppColors.textSecondary), const SizedBox(height: 12), ElevatedButton(onPressed: () => ref.read(profileProvider.notifier).fetchProfile(), child: const Text('Coba Lagi'))])));

    return Scaffold(
      appBar: AppBar(title: const TikumWordmark(), actions: [IconButton(icon: const Icon(Icons.tune), tooltip: 'Pengaturan', onPressed: () => context.push('/profile/settings'))]),
      body: RefreshIndicator(
        onRefresh: () => ref.read(profileProvider.notifier).fetchProfile(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            const SizedBox(height: 4),
            Center(child: CircleAvatar(radius: 48, backgroundColor: AppColors.surfaceSoft, backgroundImage: p.avatarUrl != null ? NetworkImage(p.avatarUrl!) : null, child: p.avatarUrl == null ? Text(p.fullName.isNotEmpty ? p.fullName[0].toUpperCase() : '?', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primary)) : null)),
            const SizedBox(height: 14),
            Text(p.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            if (p.city != null) ...[const SizedBox(height: 4), Text(p.city!, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary))],
            if (p.bio != null && p.bio!.isNotEmpty) ...[const SizedBox(height: 8), Text(p.bio!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4))],
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: () async { await context.push('/profile/edit', extra: EditProfileArgs(fullName: p.fullName, city: p.city, bio: p.bio)); ref.read(profileProvider.notifier).fetchProfile(); }, icon: const Icon(Icons.edit_outlined, size: 16), label: const Text('Edit Profil'))),

            const SizedBox(height: 24),
            Row(children: [const Text('Minat', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)), const Spacer(), TextButton(onPressed: _openInterests, child: const Text('Edit'))]),
            const SizedBox(height: 8),
            if (p.interests.isEmpty)
              GestureDetector(onTap: _openInterests, child: Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surfaceSoft, borderRadius: BorderRadius.circular(12)), child: const Column(children: [Text('Belum ada minat', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)), SizedBox(height: 4), Text('Pilih minat kamu', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary))])))
            else
              Wrap(spacing: 6, runSpacing: 6, children: p.interests.map((i) => Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: AppColors.surfaceSoft, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)), child: Text(i.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.primary)))).toList()),

            const SizedBox(height: 8),
            const Divider(),

            if (_userXp != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Level ${_userXp!.level}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                        ),
                        const SizedBox(width: 12),
                        Text('${_userXp!.totalXp} XP',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: AppColors.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _userXp!.xpToNextLevel > 0
                            ? _userXp!.currentLevelProgress /
                                _userXp!.xpToNextLevel
                            : 0,
                        minHeight: 6,
                        backgroundColor: AppColors.surfaceSoft,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                        '${_userXp!.currentLevelProgress} / ${_userXp!.xpToNextLevel} XP ke Level ${_userXp!.level + 1}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],

            _ReviewsSection(userId: p.userId),

            if (_badges.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('Badge',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _badges.map((b) => BadgeIcon(badge: b)).toList(),
              ),
            ],

            const SizedBox(height: 20),
            TextButton.icon(onPressed: () => ref.read(authProvider.notifier).logout(), icon: const Icon(Icons.logout, size: 16), label: const Text('Keluar', style: TextStyle(fontSize: 13)), style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary)),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }
}
