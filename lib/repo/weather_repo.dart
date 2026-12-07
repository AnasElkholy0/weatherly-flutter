import 'package:dio/dio.dart';

import '../models/city.dart';
import '../models/weather.dart';

class WeatherRepo {
  WeatherRepo(this._dio);

  final Dio _dio;

  Future<Weather> fetchWeather(City city) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/forecast',
      queryParameters: {
        'latitude': city.latitude,
        'longitude': city.longitude,
        'current': 'temperature_2m,wind_speed_10m',
      },
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('The weather service returned no data.');
    }
    return Weather.fromJson(data);
  }
}
