class DailyWeather {
  final String date;
  final int tempMax;
  final int tempMin;
  final String condition;
  final int weatherCode;
  final int precipitationProbability;

  const DailyWeather({
    required this.date,
    required this.tempMax,
    required this.tempMin,
    required this.condition,
    required this.weatherCode,
    required this.precipitationProbability,
  });

  factory DailyWeather.fromJson(Map<String, dynamic> json) {
    return DailyWeather(
      date: json['date'] as String,
      tempMax: (json['tempMax'] as num).toInt(),
      tempMin: (json['tempMin'] as num).toInt(),
      condition: json['condition'] as String,
      weatherCode: (json['weatherCode'] as num).toInt(),
      precipitationProbability:
          (json['precipitationProbability'] as num).toInt(),
    );
  }

  bool get isExtreme => precipitationProbability > 70;
}
