import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../profile/presentation/providers/interests_provider.dart';
import '../providers/groups_provider.dart';
import '../widgets/map_picker_sheet.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quotaController = TextEditingController();

  String? _categoryId;
  DateTime? _startDate;
  TimeOfDay? _startTime;
  String? _difficulty;
  MapPickerResult? _mapResult;
  bool _requiresApproval = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    ref.read(interestsListProvider.notifier).fetchInterests();
    _quotaController.text = '10';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _quotaController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: DateTime(now.year + 1),
      helpText: 'Tanggal Aktivitas',
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) {
      setState(() => _startTime = picked);
    }
  }

  Future<void> _openMapPicker() async {
    final result = await showModalBottomSheet<MapPickerResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: const MapPickerSheet(),
      ),
    );
    if (result != null) {
      setState(() => _mapResult = result);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori dulu'), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (_startDate == null || _startTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih tanggal dan jam'), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (_mapResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih titik kumpul di peta'), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating),
      );
      return;
    }

    final startAt = DateTime(
      _startDate!.year,
      _startDate!.month,
      _startDate!.day,
      _startTime!.hour,
      _startTime!.minute,
    );

    setState(() => _isSubmitting = true);

    final success = await ref.read(groupsProvider.notifier).createGroup(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      categoryId: _categoryId!,
      startAt: startAt.toIso8601String(),
      locationName: _mapResult!.locationName,
      latitude: _mapResult!.latitude,
      longitude: _mapResult!.longitude,
      quota: int.tryParse(_quotaController.text) ?? 10,
      difficulty: _difficulty,
      requiresApproval: _requiresApproval,
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        ref.read(groupsProvider.notifier).fetchGroups();
        context.pop();
      }
    }
  }

  String _truncateLocation(String text, int maxLen) {
    return text.length > maxLen ? '${text.substring(0, maxLen)}...' : text;
  }

  @override
  Widget build(BuildContext context) {
    final interestsState = ref.watch(interestsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Titik Kumpul'),
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Simpan', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Judul Aktivitas', hintText: 'Contoh: Hiking Gunung Gede'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Judul harus diisi';
                  if (v.trim().length < 3) return 'Minimal 3 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildCategoryDropdown(interestsState),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Deskripsi (opsional)', hintText: 'Ceritakan tentang aktivitas ini...', alignLabelWithHint: true),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Tanggal', suffixIcon: Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textSecondary)),
                        child: Text(
                          _startDate != null ? DateFormat('dd MMM yyyy', 'id_ID').format(_startDate!) : '',
                          style: TextStyle(fontSize: 14, color: _startDate != null ? AppColors.textPrimary : AppColors.textSecondary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pickTime,
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Jam', suffixIcon: Icon(Icons.access_time, size: 18, color: AppColors.textSecondary)),
                        child: Text(
                          _startTime != null ? _startTime!.format(context) : '',
                          style: TextStyle(fontSize: 14, color: _startTime != null ? AppColors.textPrimary : AppColors.textSecondary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _openMapPicker,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(color: AppColors.surfaceSoft, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.map_outlined, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Titik Kumpul', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                            const SizedBox(height: 4),
                            Text(
                              _mapResult != null ? _truncateLocation(_mapResult!.locationName, 50) : 'Pilih lokasi di peta',
                              style: TextStyle(fontSize: 14, color: _mapResult != null ? AppColors.textPrimary : AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quotaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Kuota', hintText: '2-100'),
                validator: (v) {
                  if (v != null && v.isNotEmpty) {
                    final n = int.tryParse(v);
                    if (n == null || n < 2 || n > 100) return '2-100';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildDifficultySelector(),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Butuh Persetujuan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                subtitle: const Text('Host harus approve sebelum join', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                value: _requiresApproval,
                activeThumbColor: AppColors.primary,
                onChanged: (v) => setState(() => _requiresApproval = v),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(InterestsListState state) {
    if (state.status != InterestsListStatus.loaded) {
      return const InputDecorator(
        decoration: InputDecoration(labelText: 'Kategori'),
        child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: _categoryId,
      decoration: const InputDecoration(labelText: 'Kategori'),
      hint: const Text('Pilih kategori'),
      items: state.interests.map((i) => DropdownMenuItem(value: i.id, child: Text(i.name))).toList(),
      onChanged: (v) => setState(() => _categoryId = v),
      validator: (v) => v == null ? 'Pilih kategori' : null,
    );
  }

  Widget _buildDifficultySelector() {
    final options = [
      ('Mudah', 'easy', AppColors.success),
      ('Sedang', 'medium', AppColors.warning),
      ('Sulit', 'hard', AppColors.danger),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tingkat Kesulitan (opsional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: options.map((opt) {
            final (label, value, color) = opt;
            final selected = _difficulty == value;
            return FilterChip(
              label: Text(label, style: TextStyle(fontSize: 13, color: selected ? color : AppColors.textSecondary)),
              selected: selected,
              onSelected: (_) => setState(() => _difficulty = selected ? null : value),
              selectedColor: color.withAlpha(25),
              checkmarkColor: color,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              side: BorderSide(color: selected ? color : AppColors.border),
            );
          }).toList(),
        ),
      ],
    );
  }
}

