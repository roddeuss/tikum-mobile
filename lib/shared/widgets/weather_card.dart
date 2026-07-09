import 'package:flutter/material.dart';
import '../models/weather.dart';

class WeatherCard extends StatelessWidget {
  final List<DailyWeather> daily;
  final DateTime activityDate;
  const WeatherCard({super.key, required this.daily, required this.activityDate});

  IconData _weatherIcon(int code) {
    if (code <= 1) return Icons.wb_sunny;
    if (code <= 3) return Icons.cloud;
    if (code <= 48) return Icons.foggy;
    if (code <= 55) return Icons.grain;
    if (code <= 65) return Icons.water_drop;
    if (code <= 82) return Icons.thunderstorm;
    return Icons.ac_unit;
  }

  Color _weatherColor(int code, int precip) {
    if (precip > 70) return const Color(0xFFE5484D);
    if (code <= 3 || code == 0) return const Color(0xFFF4A261);
    return const Color(0xFF3A86FF);
  }

  @override
  Widget build(BuildContext context) {
    final relevant = daily.where((d) {
      final dDate = DateTime.tryParse(d.date);
      if (dDate == null) return false;
      final diff = dDate.difference(activityDate).inDays;
      return diff >= -1 && diff <= 1;
    }).toList();

    if (relevant.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8E2DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.cloud_outlined, size: 18, color: Color(0xFF3A86FF)),
            SizedBox(width: 8),
            Text('Prakiraan Cuaca', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1F2933))),
          ]),
          const SizedBox(height: 12),
          Row(
            children: relevant.map((d) {
              final dDate = DateTime.tryParse(d.date);
              final diff = dDate != null ? dDate.difference(activityDate).inDays : 0;
              final dayLabel = diff == -1 ? 'H-1' : diff == 0 ? 'Hari H' : 'H+1';
              final isActivityDay = diff == 0;
              final color = _weatherColor(d.weatherCode, d.precipitationProbability);
              return Expanded(
                child: Column(
                  children: [
                    Text(dayLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                      color: isActivityDay ? const Color(0xFF2F7D5C) : const Color(0xFF64748B))),
                    const SizedBox(height: 6),
                    Icon(_weatherIcon(d.weatherCode), size: 28, color: color),
                    const SizedBox(height: 4),
                    Text('${d.tempMax}°', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1F2933))),
                    Text('${d.tempMin}°', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    const SizedBox(height: 2),
                    Text(d.condition, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (d.isExtreme) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: const Color(0xFFE5484D).withAlpha(25), borderRadius: BorderRadius.circular(4)),
                        child: const Text('Warning', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFFE5484D))),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
