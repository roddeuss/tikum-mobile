import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/tikum_logo.dart';
import '../../../profile/presentation/providers/interests_provider.dart';
import '../../../groups/presentation/providers/groups_provider.dart';
import '../../../groups/presentation/widgets/group_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(interestsListProvider.notifier).fetchInterests();
      _fetchGroups();
    });
  }

  void _fetchGroups() {
    ref.read(groupsProvider.notifier).fetchGroups(categoryId: _selectedCategoryId);
  }

  @override
  Widget build(BuildContext context) {
    final groupsState = ref.watch(groupsProvider);
    final interestsState = ref.watch(interestsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const TikumWordmark(),
      ),
      body: Column(
        children: [
          _buildFilterBar(interestsState),
          Expanded(child: _buildContent(groupsState)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/groups/create'),
        child: const Icon(Icons.add, size: 24),
      ),
    );
  }

  Widget _buildFilterBar(InterestsListState state) {
    return Container(
      height: 52,
      padding: const EdgeInsets.only(left: 20, top: 8, bottom: 4),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: state.status == InterestsListStatus.loaded
          ? ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.interests.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                if (i == 0) return _filterChip('Semua', null);
                final interest = state.interests[i - 1];
                return _filterChip(interest.name, interest.id);
              },
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _filterChip(String label, String? categoryId) {
    final isSelected = _selectedCategoryId == categoryId;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategoryId = isSelected ? null : categoryId);
        _fetchGroups();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(GroupsState state) {
    if (state.status == GroupsStatus.loading && state.groups.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == GroupsStatus.error && state.groups.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 32),
          Icon(Icons.cloud_off_outlined, size: 56, color: AppColors.textSecondary.withAlpha(80)),
          const SizedBox(height: 16),
          Text(state.errorMessage ?? 'Gagal memuat', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          FilledButton.tonal(onPressed: _fetchGroups, child: const Text('Coba Lagi')),
        ]),
      );
    }

    if (state.groups.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.place_outlined, size: 72, color: AppColors.primary.withAlpha(60)),
          const SizedBox(height: 20),
          Text('Mau kumpul ke mana?', style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.01)),
          const SizedBox(height: 8),
          Text('Belum ada Titik Kumpul di dekatmu.\nJadi yang pertama buat!', textAlign: TextAlign.center, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.5)),
          const SizedBox(height: 24),
          FilledButton.icon(onPressed: () => context.push('/groups/create'), icon: const Icon(Icons.add, size: 18), label: const Text('Buat Titik Kumpul')),
        ]),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _fetchGroups(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: state.groups.length,
        itemBuilder: (context, index) {
          return GroupCard(group: state.groups[index]);
        },
      ),
    );
  }
}
