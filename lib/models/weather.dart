class Weather {
  const Weather({
    required this.temperature,
    required this.windSpeed,
    this.lastUpdated,
  });

  final double temperature;
  final double windSpeed;
  final DateTime? lastUpdated;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>?;
    if (current == null) {
      throw const FormatException('The weather response had no current data.');
    }
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      lastUpdated:
          current['time'] == null
              ? null
              : DateTime.tryParse(current['time'] as String),
    );
  }
}
