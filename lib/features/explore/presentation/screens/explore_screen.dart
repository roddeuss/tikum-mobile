import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/models/group.dart';
import '../../../../shared/widgets/group_avatar.dart';

const _jakartaLat = -6.2088;
const _jakartaLng = 106.8456;
const _defaultRadiusKm = 10.0;

const _difficultyOptions = ['Semua', 'Mudah', 'Sedang', 'Sulit'];

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  final _mapCtrl = MapController();
  Timer? _debounce;
  List<Group> _groups = [];
  bool _loading = false;
  bool _showMap = true;
  String? _query;

  double _latitude = _jakartaLat;
  double _longitude = _jakartaLng;
  double _radiusKm = _defaultRadiusKm;
  String? _difficulty;
  bool _slotsAvailable = false;

  bool _locationReady = false;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _getLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() {
            _latitude = _jakartaLat;
            _longitude = _jakartaLng;
            _locationReady = true;
          });
          _search();
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            setState(() {
              _latitude = _jakartaLat;
              _longitude = _jakartaLng;
              _locationReady = true;
            });
            _search();
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _latitude = _jakartaLat;
            _longitude = _jakartaLng;
            _locationReady = true;
          });
          _search();
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (mounted) {
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
          _locationReady = true;
        });
        _search();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _latitude = _jakartaLat;
          _longitude = _jakartaLng;
          _locationReady = true;
        });
        _search();
      }
    }
  }

  void _onChange(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() => _query = v.trim());
      _search();
    });
  }

  void _onFilterChange() {
    _search();
  }

  Future<void> _search() async {
    if (!_locationReady) return;
    setState(() => _loading = true);
    try {
      final params = <String, dynamic>{
        'latitude': _latitude,
        'longitude': _longitude,
        'radiusKm': _radiusKm,
        'limit': 50,
      };
      if (_query != null && _query!.isNotEmpty) params['search'] = _query;
      if (_difficulty != null) params['difficulty'] = _difficulty;
      if (_slotsAvailable) params['slotsAvailable'] = true;

      final res = await ApiClient.instance.dio.get('/groups', queryParameters: params);
      setState(() {
        _groups = (res.data['groups'] as List)
            .map((j) => Group.fromJson(j as Map<String, dynamic>))
            .toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  List<Group> get _withLoc => _groups
      .where((g) => g.latitude != null && g.longitude != null)
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: SizedBox(
          height: 40,
          child: TextField(
            controller: _searchCtrl,
            onChanged: _onChange,
            style: GoogleFonts.plusJakartaSans(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Cari aktivitas...',
              hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 14, color: AppColors.textSecondary),
              prefixIcon: const Icon(
                  Icons.search, size: 20, color: AppColors.textSecondary),
              suffixIcon: _query?.isNotEmpty == true
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        _onChange('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.surfaceSoft,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(_showMap ? Icons.list : Icons.map_outlined),
            onPressed: () => setState(() => _showMap = !_showMap),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _showMap
                    ? _buildMap()
                    : _buildList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...List.generate(_difficultyOptions.length, (i) {
            final label = _difficultyOptions[i];
            final selected = i == 0
                ? _difficulty == null
                : _difficulty == label;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.onPrimary : AppColors.textSecondary,
                  ),
                ),
                selected: selected,
                selectedColor: AppColors.primary,
                checkmarkColor: AppColors.onPrimary,
                backgroundColor: AppColors.surfaceSoft,
                side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                onSelected: (_) {
                  setState(() {
                    _difficulty = i == 0 ? null : label;
                  });
                  _onFilterChange();
                },
              ),
            );
          }),
          const VerticalDivider(width: 1, thickness: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _buildRadiusSlider(),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: FilterChip(
              label: Text(
                'Slot Tersedia',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _slotsAvailable
                      ? AppColors.onPrimary
                      : AppColors.textSecondary,
                ),
              ),
              selected: _slotsAvailable,
              selectedColor: AppColors.primary,
              checkmarkColor: AppColors.onPrimary,
              backgroundColor: AppColors.surfaceSoft,
              side: BorderSide(
                color: _slotsAvailable ? AppColors.primary : AppColors.border,
              ),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              onSelected: (v) {
                setState(() => _slotsAvailable = v);
                _onFilterChange();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadiusSlider() {
    return SizedBox(
      width: 140,
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              '${_radiusKm.toInt()} km',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                activeTrackColor: AppColors.primary,
                inactiveTrackColor: AppColors.border,
                thumbColor: AppColors.primary,
                overlayColor: AppColors.primary.withAlpha(30),
              ),
              child: Slider(
                value: _radiusKm,
                min: 1,
                max: 50,
                divisions: 49,
                label: '${_radiusKm.toInt()} km',
                onChanged: (v) => setState(() => _radiusKm = v),
                onChangeEnd: (_) => _onFilterChange(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    final groups = _withLoc;
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapCtrl,
          options: MapOptions(
            initialCenter: LatLng(_latitude, _longitude),
            initialZoom: 12,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.tikum.app',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  width: 30,
                  height: 30,
                  point: LatLng(_latitude, _longitude),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      color: AppColors.secondary,
                    ),
                    child: const Icon(Icons.my_location, size: 16, color: Colors.white),
                  ),
                ),
                ...groups.map((g) => Marker(
                      width: 40,
                      height: 40,
                      point: LatLng(g.latitude!, g.longitude!),
                      child: GestureDetector(
                        onTap: () => context.push('/groups/${g.id}'),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(40),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.place,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    )),
              ],
            ),
          ],
        ),
        Positioned(
          top: 12,
          right: 12,
          child: FloatingActionButton.small(
            heroTag: 'my_location_btn',
            onPressed: () {
              _mapCtrl.move(LatLng(_latitude, _longitude), 14);
            },
            backgroundColor: AppColors.surface,
            child: const Icon(Icons.my_location, color: AppColors.primary),
          ),
        ),
        if (groups.isNotEmpty)
          Positioned(
            bottom: 16,
            left: 20,
            right: 20,
            child: SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: groups.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) => SizedBox(
                  width: 200,
                  child: GestureDetector(
                    onTap: () => context.push('/groups/${groups[i].id}'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(20),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          GroupAvatar(
                              title: groups[i].title, radius: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              groups[i].title,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildList() {
    if (_groups.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.explore_outlined,
                size: 64, color: AppColors.textSecondary.withAlpha(80)),
            const SizedBox(height: 16),
            Text(
              _query?.isNotEmpty == true ? 'Tidak ada hasil' : 'Jelajahi aktivitas',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: _groups.length,
      itemBuilder: (ctx, i) => _tile(_groups[i]),
    );
  }

  Widget _tile(Group g) {
    return GestureDetector(
      onTap: () => context.push('/groups/${g.id}'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            GroupAvatar(title: g.title, radius: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    g.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (g.locationName != null)
                    Text(g.locationName!,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
