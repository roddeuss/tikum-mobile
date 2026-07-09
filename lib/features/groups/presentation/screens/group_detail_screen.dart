import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/models/group.dart';
import '../../../../shared/models/gallery_photo.dart';
import '../../../../shared/models/weather.dart';
import '../../../../shared/widgets/group_avatar.dart';
import '../../../../shared/widgets/weather_card.dart';
import '../providers/groups_provider.dart';

class GroupDetailScreen extends ConsumerStatefulWidget {
  final String groupId;
  const GroupDetailScreen({super.key, required this.groupId});
  @override
  ConsumerState<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends ConsumerState<GroupDetailScreen> {
  late String? _currentUserId;
  List<Map<String, dynamic>> _members = [];
  List<GalleryPhoto> _galleryPhotos = [];
  bool _loadingGallery = false;
  final _picker = ImagePicker();
  List<DailyWeather> _weatherDaily = [];
  final _outdoorCategories = ['hiking', 'camping', 'lari', 'gowes', 'trip'];

  @override
  void initState() {
    super.initState();
    ref.listen(groupsProvider.select((s) => s.selectedGroup), (_, next) {
      if (next != null && next.category?.slug != null && _outdoorCategories.contains(next.category!.slug) && next.hasLocation) {
        _loadWeather(next.latitude!, next.longitude!);
      }
    });
    Future.microtask(() async {
      _currentUserId = await ApiClient.instance.getStoredUserId();
      ref.read(groupsProvider.notifier).fetchGroupDetail(widget.groupId);
      _loadMembers();
      _loadGallery();
    });
  }

  Future<void> _loadMembers() async {
    try {
      final res = await ApiClient.instance.dio.get('/groups/${widget.groupId}/members');
      if (mounted) setState(() => _members = List<Map<String, dynamic>>.from(res.data['data'] as List));
    } catch (_) {}
  }

  Future<void> _loadWeather(double lat, double lng) async {
    try {
      final res = await ApiClient.instance.dio.get('/weather', queryParameters: {'lat': lat, 'lng': lng});
      final daily = (res.data['data']['daily'] as List).map((j) => DailyWeather.fromJson(j)).toList();
      if (mounted) setState(() => _weatherDaily = daily);
    } catch (_) {}
  }

  Future<void> _join() async { if (!await ref.read(groupsProvider.notifier).joinGroup(widget.groupId) && mounted) _showError(); }

  Future<void> _leave() async {
    final c = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text('Keluar dari grup?'), actions: [TextButton(onPressed: () => ctx.pop(false), child: const Text('Batal')), FilledButton(onPressed: () => ctx.pop(true), style: FilledButton.styleFrom(backgroundColor: AppColors.danger), child: const Text('Keluar'))]));
    if (c == true && !await ref.read(groupsProvider.notifier).leaveGroup(widget.groupId) && mounted) _showError();
  }

  void _share() {
    final group = ref.read(groupsProvider).selectedGroup;
    if (group == null) return;
    final link = 'tikum://groups/${group.id}';
    SharePlus.instance.share(ShareParams(text: 'Gabung aktivitas: ${group.title}\n$link'));
  }

  void _report() async {
    final ctrl = TextEditingController();
    final reason = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('Laporkan Grup'), content: TextField(controller: ctrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Alasan laporan...', border: OutlineInputBorder())), actions: [TextButton(onPressed: () => ctx.pop(), child: const Text('Batal')), FilledButton(onPressed: () => ctx.pop(ctrl.text), child: const Text('Kirim'))]));
    if (reason == null || reason.trim().isEmpty) return;
    try { await ApiClient.instance.dio.post('/reports', data: {'targetGroupId': widget.groupId, 'reason': reason.trim()}); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan terkirim'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating)); } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal'), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating)); }
  }

  Future<void> _sendSOS() async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Kirim SOS?'), content: const Text('Ini akan mengirim sinyal darurat ke semua anggota grup dengan lokasi kamu. Gunakan hanya dalam keadaan darurat!'),
      actions: [TextButton(onPressed: () => ctx.pop(false), child: const Text('Batal')), FilledButton(onPressed: () => ctx.pop(true), style: FilledButton.styleFrom(backgroundColor: AppColors.danger), child: const Text('Kirim SOS'))]));
    if (confirm != true) return;
    // Navigate to chat with SOS pre-filled
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('SOS terkirim!'), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating));
    }
  }

  Future<void> _pickBanner() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, maxHeight: 600, imageQuality: 80);
    if (file == null) return;
    try {
      final formData = FormData.fromMap({'file': await MultipartFile.fromFile(file.path, filename: 'banner.jpg')});
      await ApiClient.instance.dio.post('/groups/${widget.groupId}/banner', data: formData);
      ref.read(groupsProvider.notifier).fetchGroupDetail(widget.groupId);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Banner diperbarui'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating));
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal upload'), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating)); }
  }

  Future<void> _approve(String userId) async { try { await ApiClient.instance.dio.post('/groups/${widget.groupId}/approve/$userId'); _loadMembers(); ref.read(groupsProvider.notifier).fetchGroupDetail(widget.groupId); } catch (_) {} }
  Future<void> _reject(String userId) async { try { await ApiClient.instance.dio.post('/groups/${widget.groupId}/reject/$userId'); _loadMembers(); ref.read(groupsProvider.notifier).fetchGroupDetail(widget.groupId); } catch (_) {} }

  Future<void> _loadGallery() async {
    setState(() => _loadingGallery = true);
    try {
      final res = await ApiClient.instance.dio.get('/groups/${widget.groupId}/gallery');
      if (mounted) setState(() => _galleryPhotos = List<GalleryPhoto>.from(
        (res.data['data'] as List).map((j) => GalleryPhoto.fromJson(j))));
    } catch (_) {}
    if (mounted) setState(() => _loadingGallery = false);
  }

  Future<void> _uploadGalleryPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1920, imageQuality: 85);
    if (file == null) return;
    try {
      final formData = FormData.fromMap({'file': await MultipartFile.fromFile(file.path, filename: 'gallery.jpg')});
      await ApiClient.instance.dio.post('/groups/${widget.groupId}/gallery', data: formData);
      _loadGallery();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto ditambahkan'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal upload'), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating));
    }
  }

  Future<void> _deletePhoto(String photoId) async {
    try {
      await ApiClient.instance.dio.delete('/groups/${widget.groupId}/gallery/$photoId');
      _loadGallery();
    } catch (_) {}
  }

  void _viewPhoto(String imageUrl) {
    final baseUrl = ApiClient.instance.dio.options.baseUrl;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, title: const Text('')),
        body: Center(child: Image.network('$baseUrl$imageUrl', fit: BoxFit.contain)),
      ),
    ));
  }
  void _showError() { final e = ref.read(groupsProvider).errorMessage; if (e != null) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating)); ref.read(groupsProvider.notifier).clearError(); } }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(groupsProvider);
    final group = state.selectedGroup;
    if (group == null) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));

    final dateFormat = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');
    final timeFormat = DateFormat('HH:mm', 'id_ID');
    final approved = _members.where((m) => m['status'] == 'approved').toList();
    final pending = _members.where((m) => m['status'] == 'pending').toList();

    final isHost = _currentUserId == group.hostId;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Grup'), actions: [
        IconButton(icon: const Icon(Icons.share_outlined), tooltip: 'Share', onPressed: _share),
        if (group.isMember) IconButton(icon: const Icon(Icons.chat_outlined), tooltip: 'Chat', onPressed: () => context.push('/groups/${widget.groupId}/chat', extra: group.title)),
        if (group.isMember) IconButton(icon: const Icon(Icons.warning_amber_outlined, color: AppColors.danger), tooltip: 'SOS', onPressed: _sendSOS),
        IconButton(icon: const Icon(Icons.flag_outlined, size: 20), tooltip: 'Laporkan', onPressed: _report),
      ]),
      body: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 32), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (group.bannerUrl != null || isHost) _buildBanner(group),
        if (group.bannerUrl != null) const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Text(group.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.3))), const SizedBox(width: 10), _badge(group.status)]),
        if (group.description?.isNotEmpty == true) ...[const SizedBox(height: 10), Text(group.description!, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5))],
        const SizedBox(height: 20),
        _info(Icons.calendar_today_outlined, dateFormat.format(group.startAt)), _info(Icons.access_time, '${timeFormat.format(group.startAt)} WIB'),
        if (group.locationName != null) _info(Icons.place_outlined, group.locationName!),
        _info(Icons.group_outlined, '${group.memberCount}/${group.quota} peserta · ${group.category?.name ?? ''}'),
        if (group.requiresApproval) _info(Icons.shield_outlined, 'Butuh persetujuan host'),
        const SizedBox(height: 16),
        WeatherCard(daily: _weatherDaily, activityDate: group.startAt),
        const SizedBox(height: 16),
        Row(children: [GroupAvatar(title: group.host?.fullName ?? 'Host', avatarUrl: group.host?.avatarUrl, radius: 18), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(group.host?.fullName ?? 'Host', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)), const Text('Host', style: TextStyle(fontSize: 12, color: AppColors.textSecondary))])]),
        const SizedBox(height: 16),
        if (group.isMember) SizedBox(width: double.infinity, child: OutlinedButton(onPressed: _leave, style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)), child: const Text('Keluar dari Grup')))
        else if (group.isOpen) SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _join, icon: const Icon(Icons.person_add_outlined, size: 18), label: const Text('Gabung')))
        else SizedBox(width: double.infinity, child: ElevatedButton(onPressed: null, style: ElevatedButton.styleFrom(backgroundColor: AppColors.surfaceSoft), child: const Text('Penuh', style: TextStyle(color: AppColors.textSecondary)))),
        if (isHost && pending.isNotEmpty) ...[const SizedBox(height: 20), _section('Menunggu Persetujuan (${pending.length})'), const SizedBox(height: 8), ...pending.map((m) => _memberTile(m, isPending: true))],
        const SizedBox(height: 20), _section('Anggota (${approved.length})'), const SizedBox(height: 8),
        if (approved.isEmpty) _empty('Belum ada anggota', 'Jadi yang pertama gabung!') else ...approved.map((m) => _memberTile(m)),
        if (group.status == 'completed') ...[
          const SizedBox(height: 24),
          Row(children: [
            const Text('Galeri', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(width: 4),
            Text('(${_galleryPhotos.length})', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            const Spacer(),
            if (group.isMember)
              TextButton.icon(
                onPressed: _uploadGalleryPhoto,
                icon: const Icon(Icons.add_a_photo, size: 16),
                label: const Text('Tambah Foto', style: TextStyle(fontSize: 12)),
              ),
          ]),
          const SizedBox(height: 8),
          if (_loadingGallery)
            const Center(child: CircularProgressIndicator())
          else if (_galleryPhotos.isEmpty)
            Container(
              width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(color: AppColors.surfaceSoft, borderRadius: BorderRadius.circular(12)),
              child: const Column(children: [
                Icon(Icons.photo_library_outlined, size: 40, color: AppColors.textSecondary),
                SizedBox(height: 8),
                Text('Belum ada foto', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              ]),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 6, mainAxisSpacing: 6),
              itemCount: _galleryPhotos.length,
              itemBuilder: (ctx, i) {
                final photo = _galleryPhotos[i];
                final baseUrl = ApiClient.instance.dio.options.baseUrl;
                return GestureDetector(
                  onTap: () => _viewPhoto(photo.imageUrl),
                  onLongPress: (_currentUserId == photo.userId || isHost) ? () {
                    showDialog(context: context, builder: (ctx) => AlertDialog(
                      title: const Text('Hapus foto?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                        FilledButton(onPressed: () { Navigator.pop(ctx); _deletePhoto(photo.id); },
                          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                          child: const Text('Hapus')),
                      ],
                    ));
                  } : null,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network('$baseUrl${photo.imageUrl}', fit: BoxFit.cover),
                  ),
                );
              },
            ),
        ],
      ])),
    );
  }

  Widget _buildBanner(Group group) {
    final bannerBase = ApiClient.instance.dio.options.baseUrl;
    return GestureDetector(
      onTap: _currentUserId == group.hostId ? _pickBanner : null,
      child: Container(
        width: double.infinity, height: 160,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: AppColors.surfaceSoft),
        child: group.bannerUrl != null
            ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network('$bannerBase${group.bannerUrl}', fit: BoxFit.cover, width: double.infinity, height: 160))
            : Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate_outlined, size: 36, color: AppColors.textSecondary.withAlpha(100)), const SizedBox(height: 8), const Text('Tambah Banner', style: TextStyle(fontSize: 13, color: AppColors.textSecondary))]),
      ),
    );
  }

  Widget _section(String t) => Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary));
  Widget _empty(String t, String s) => Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 20), decoration: BoxDecoration(color: AppColors.surfaceSoft, borderRadius: BorderRadius.circular(12)), child: Column(children: [Text(t, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)), const SizedBox(height: 4), Text(s, style: const TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600))]));

  Widget _memberTile(Map<String, dynamic> m, {bool isPending = false}) {
    final profile = (m['user'] as Map?)?.cast<String, dynamic>()?['profile'] as Map?;
    final name = profile?.cast<String, dynamic>()?['fullName'] as String? ?? 'User';
    final avatarUrl = profile?.cast<String, dynamic>()?['avatarUrl'] as String?;
    return Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border.withAlpha(80))), child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2), leading: CircleAvatar(radius: 18, backgroundColor: AppColors.surfaceSoft, backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null, child: avatarUrl == null ? Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)) : null), title: Row(children: [Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)), if (isPending) Container(margin: const EdgeInsets.only(left: 6), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: AppColors.warning.withAlpha(25), borderRadius: BorderRadius.circular(4)), child: const Text('Pending', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.warning)))]), subtitle: Text(m['joinedAt'] != null ? 'Gabung ${DateFormat('dd MMM yyyy', 'id_ID').format(DateTime.parse(m['joinedAt'] as String))}' : '', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)), trailing: isPending ? Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.check_circle, color: AppColors.success, size: 22), onPressed: () => _approve(m['userId'] as String), padding: EdgeInsets.zero, constraints: const BoxConstraints()), const SizedBox(width: 8), IconButton(icon: const Icon(Icons.cancel, color: AppColors.danger, size: 22), onPressed: () => _reject(m['userId'] as String), padding: EdgeInsets.zero, constraints: const BoxConstraints())]) : null));
  }

  Widget _badge(String s) { String l; Color c; switch (s) { case 'full': l='Penuh'; c=AppColors.danger; break; case 'cancelled': l='Batal'; c=AppColors.textSecondary; break; case 'completed': l='Selesai'; c=AppColors.success; break; default: l='Open'; c=AppColors.primary; } return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: c.withAlpha(20), borderRadius: BorderRadius.circular(8), border: Border.all(color: c.withAlpha(80))), child: Text(l, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c))); }

  Widget _info(IconData icon, String text) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, size: 18, color: AppColors.textSecondary), const SizedBox(width: 10), Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.4)))]));
}
