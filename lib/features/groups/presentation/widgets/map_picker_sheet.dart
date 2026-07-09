import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import '../../../../core/theme/app_colors.dart';

class MapPickerResult {
  final double latitude;
  final double longitude;
  final String locationName;
  const MapPickerResult(this.latitude, this.longitude, this.locationName);
}

class MapPickerSheet extends StatefulWidget {
  final double initialLat;
  final double initialLng;
  const MapPickerSheet({
    super.key,
    this.initialLat = -6.2088,
    this.initialLng = 106.8456,
  });

  @override
  State<MapPickerSheet> createState() => _MapPickerSheetState();
}

class _MapPickerSheetState extends State<MapPickerSheet> {
  late final MapController _mapCtrl;
  late LatLng _selectedPoint;
  String _locationName = '';
  bool _loadingName = false;
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _selectedPoint = LatLng(widget.initialLat, widget.initialLng);
    _mapCtrl = MapController();
    _reverseGeocode();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _reverseGeocode() async {
    setState(() => _loadingName = true);
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?lat=${_selectedPoint.latitude}'
        '&lon=${_selectedPoint.longitude}'
        '&format=json&accept-language=id',
      );
      final res = await http.get(url, headers: {'User-Agent': 'TikumApp/1.0'});
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() => _locationName = data['display_name'] ?? 'Titik dipilih');
      }
    } catch (_) {
      setState(() => _locationName = '${_selectedPoint.latitude.toStringAsFixed(4)}, ${_selectedPoint.longitude.toStringAsFixed(4)}');
    }
    setState(() => _loadingName = false);
  }

  Future<void> _search(String query) async {
    if (query.trim().length < 3) return;
    setState(() => _searching = true);
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeComponent(query)}'
        '&format=json&accept-language=id&limit=5',
      );
      final res = await http.get(url, headers: {'User-Agent': 'TikumApp/1.0'});
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as List;
        setState(() => _searchResults = data.cast<Map<String, dynamic>>());
      }
    } catch (_) {}
    setState(() => _searching = false);
  }

  void _selectResult(Map<String, dynamic> result) {
    final lat = double.parse(result['lat']);
    final lon = double.parse(result['lon']);
    final point = LatLng(lat, lon);
    setState(() {
      _selectedPoint = point;
      _searchResults = [];
    });
    _mapCtrl.move(point, 16);
    _reverseGeocode();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Cari tempat...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surfaceSoft,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
          if (_searchResults.isNotEmpty)
            SizedBox(
              height: 200,
              child: ListView.separated(
                itemCount: _searchResults.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (ctx, i) {
                  final r = _searchResults[i];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.place, color: AppColors.primary),
                    title: Text(r['display_name'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                    onTap: () => _selectResult(r),
                  );
                },
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapCtrl,
                  options: MapOptions(
                    initialCenter: _selectedPoint,
                    initialZoom: 14,
                    onTap: (_, point) {
                      setState(() => _selectedPoint = point);
                      _reverseGeocode();
                    },
                  ),
                  children: [
                    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.tikum.app'),
                    MarkerLayer(
                      markers: [
                        Marker(
                          width: 40, height: 40,
                          point: _selectedPoint,
                          child: const Icon(Icons.location_on, color: AppColors.danger, size: 40),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  bottom: 16, left: 20, right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: Row(
                      children: [
                        const Icon(Icons.place, color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _loadingName
                              ? const SizedBox(height: 14, child: LinearProgressIndicator())
                              : Text(_locationName.isNotEmpty ? _locationName : 'Geser peta untuk pilih lokasi', style: const TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(MapPickerResult(
                    _selectedPoint.latitude,
                    _selectedPoint.longitude,
                    _locationName,
                  ));
                },
                child: const Text('Pilih Lokasi Ini'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
