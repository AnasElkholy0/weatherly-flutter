import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../repo/weather_repo.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.open-meteo.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: const {'Accept': 'application/json'},
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  return WeatherRepo(ref.watch(dioProvider));
});

class SelectedCityNotifier extends Notifier<City> {
  @override
  City build() => City.supported.first;

  void select(City city) => state = city;
}

final selectedCityProvider = NotifierProvider<SelectedCityNotifier, City>(
  SelectedCityNotifier.new,
);

final weatherProvider = FutureProvider<Weather>((ref) {
  final city = ref.watch(selectedCityProvider);
  return ref.watch(weatherRepoProvider).fetchWeather(city);
});
