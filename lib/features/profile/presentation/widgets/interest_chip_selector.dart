import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/interest.dart';
import '../providers/interests_provider.dart';
import '../providers/profile_provider.dart';
import 'package:go_router/go_router.dart';

class InterestChipSelector extends ConsumerStatefulWidget {
  final List<Interest> selected;

  const InterestChipSelector({super.key, required this.selected});

  @override
  ConsumerState<InterestChipSelector> createState() =>
      _InterestChipSelectorState();
}

class _InterestChipSelectorState extends ConsumerState<InterestChipSelector> {
  late List<Interest> _selected;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.selected);
    Future.microtask(() {
      ref.read(interestsListProvider.notifier).fetchInterests();
    });
  }

  bool _isSelected(Interest interest) {
    return _selected.any((s) => s.id == interest.id);
  }

  void _toggle(Interest interest) {
    setState(() {
      if (_isSelected(interest)) {
        _selected.removeWhere((s) => s.id == interest.id);
      } else {
        if (_selected.length < 20) {
          _selected.add(interest);
        }
      }
    });
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    await ref.read(profileProvider.notifier).replaceInterests(_selected);
    if (mounted) {
      setState(() => _isSaving = false);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final interestsState = ref.watch(interestsListProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pilih Minat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${_selected.length}/20',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pilih aktivitas favorit kamu',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _buildContent(interestsState, scrollController),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(
    InterestsListState state,
    ScrollController scrollController,
  ) {
    if (state.status == InterestsListStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == InterestsListStatus.error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ?? 'Gagal memuat',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () =>
                  ref.read(interestsListProvider.notifier).fetchInterests(),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: state.interests.map((interest) {
            final selected = _isSelected(interest);
            return FilterChip(
              label: Text(interest.name),
              selected: selected,
              onSelected: (_) => _toggle(interest),
              selectedColor: AppColors.surfaceSoft,
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textPrimary,
              ),
              side: BorderSide(
                color: selected ? AppColors.primary : AppColors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}


