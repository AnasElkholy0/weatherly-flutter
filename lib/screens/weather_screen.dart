import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../providers/weather_providers.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(selectedCityProvider);
    final weather = ref.watch(weatherProvider);
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 390;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF202F55), Color(0xFF11192D), Color(0xFF101625)],
            stops: [0, .48, 1],
          ),
        ),
        child: Stack(
          children: [
            const _AmbientGlow(),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 22 : 30,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        _AppBar(
                          onRefresh: () => ref.invalidate(weatherProvider),
                          isRefreshing: weather.isLoading,
                        ),
                        const SizedBox(height: 26),
                        _CityPicker(city: city),
                        const SizedBox(height: 8),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 450),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: weather.when(
                              loading:
                                  () => const _LoadingView(
                                    key: ValueKey('loading'),
                                  ),
                              error:
                                  (error, _) => _ErrorView(
                                    key: const ValueKey('error'),
                                    onRetry:
                                        () => ref.invalidate(weatherProvider),
                                  ),
                              data:
                                  (value) => _WeatherContent(
                                    key: ValueKey(city.name),
                                    city: city,
                                    weather: value,
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const _Footer(),
                        const SizedBox(height: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar({required this.onRefresh, required this.isRefreshing});

  final VoidCallback onRefresh;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: .08)),
        ),
        child: const Icon(Icons.wb_twilight_rounded, color: Color(0xFFFFD98B)),
      ),
      const SizedBox(width: 11),
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEATHERLY',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.2,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'LIVE CONDITIONS',
            style: TextStyle(
              fontSize: 9,
              color: Color(0xFF9FAEC8),
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
      const Spacer(),
      IconButton.filledTonal(
        tooltip: 'Refresh weather',
        onPressed: isRefreshing ? null : onRefresh,
        style: IconButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: .09),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        icon:
            isRefreshing
                ? const SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                : const Icon(Icons.refresh_rounded),
      ),
    ],
  );
}

class _CityPicker extends ConsumerWidget {
  const _CityPicker({required this.city});

  final City city;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Icons.location_on_rounded, size: 16, color: Color(0xFFFFC978)),
      const SizedBox(width: 5),
      DropdownButton<City>(
        value: city,
        underline: const SizedBox.shrink(),
        dropdownColor: const Color(0xFF263452),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: Color(0xFFAAB8D0),
        ),
        style: const TextStyle(
          fontSize: 15,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        items: City.supported
            .map(
              (item) => DropdownMenuItem(value: item, child: Text(item.name)),
            )
            .toList(growable: false),
        onChanged: (value) {
          if (value != null) {
            ref.read(selectedCityProvider.notifier).select(value);
          }
        },
      ),
    ],
  );
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent({super.key, required this.city, required this.weather});

  final City city;
  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final condition = _condition(weather.temperature);
    return LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'RIGHT NOW',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: .55),
                      letterSpacing: 2.6,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _HeroWeather(
                    temperature: weather.temperature,
                    icon: condition.$1,
                    color: condition.$2,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    condition.$3,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFE3EAF6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${city.name} · ${city.latitude.toStringAsFixed(2)}°, ${city.longitude.toStringAsFixed(2)}°',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFAAB8CE),
                      letterSpacing: .25,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.device_thermostat_rounded,
                          label: 'TEMPERATURE',
                          value: '${weather.temperature.round()}°',
                          accent: const Color(0xFFFFC879),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.air_rounded,
                          label: 'WIND SPEED',
                          value: '${weather.windSpeed.toStringAsFixed(1)} km/h',
                          accent: const Color(0xFF92D8FF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _UpdatedCard(time: weather.lastUpdated),
                ],
              ),
            ),
          ),
    );
  }
}

class _HeroWeather extends StatelessWidget {
  const _HeroWeather({
    required this.temperature,
    required this.icon,
    required this.color,
  });

  final double temperature;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 220,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 204,
          height: 204,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: .16),
                color.withValues(alpha: .025),
                Colors.transparent,
              ],
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 36,
          child: Icon(
            Icons.auto_awesome_rounded,
            size: 18,
            color: Colors.white.withValues(alpha: .64),
          ),
        ),
        Positioned(
          top: 40,
          left: 42,
          child: Icon(
            Icons.circle,
            size: 6,
            color: Colors.white.withValues(alpha: .48),
          ),
        ),
        Positioned(
          bottom: 34,
          right: 45,
          child: Icon(
            Icons.circle,
            size: 5,
            color: Colors.white.withValues(alpha: .42),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 76,
              color: color,
              shadows: [
                Shadow(color: color.withValues(alpha: .4), blurRadius: 28),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '${temperature.round()}°',
              style: const TextStyle(
                fontSize: 91,
                height: .98,
                fontWeight: FontWeight.w300,
                letterSpacing: -5,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) => _GlassCard(
    padding: const EdgeInsets.all(15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: accent),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  letterSpacing: 1.15,
                  color: Color(0xFFAEBAD0),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w600,
              letterSpacing: -.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class _UpdatedCard extends StatelessWidget {
  const _UpdatedCard({required this.time});

  final DateTime? time;

  @override
  Widget build(BuildContext context) => _GlassCard(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    child: Row(
      children: [
        const Icon(Icons.schedule_rounded, size: 16, color: Color(0xFF9AB0D1)),
        const SizedBox(width: 9),
        const Text(
          'Last updated',
          style: TextStyle(fontSize: 12, color: Color(0xFFB7C2D6)),
        ),
        const Spacer(),
        Text(
          time == null
              ? '—'
              : DateFormat('MMM d · HH:mm').format(time!.toLocal()),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFFE5ECF8),
          ),
        ),
      ],
    ),
  );
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child, required this.padding});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .065),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: .09)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x16000000),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: child,
      ),
    ),
  );
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 54,
          height: 54,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Color(0xFF9DD7FF),
          ),
        ),
        SizedBox(height: 20),
        Text(
          'Reading the skies…',
          style: TextStyle(color: Color(0xFFDCE6F6), fontSize: 15),
        ),
        SizedBox(height: 7),
        Text(
          'Fetching live conditions',
          style: TextStyle(color: Color(0xFF9FAEC8), fontSize: 12),
        ),
      ],
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: _GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 44,
            color: Color(0xFF9DD7FF),
          ),
          const SizedBox(height: 14),
          const Text(
            'Weather is taking a moment',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 7),
          const Text(
            'Check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFAEBAD0), fontSize: 13),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: Color(0xFF77D9B0),
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: 7),
      const Text(
        'LIVE DATA  ·  OPEN-METEO',
        style: TextStyle(
          fontSize: 9,
          color: Color(0xFF8D9CB7),
          letterSpacing: 1.45,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Align(
      alignment: const Alignment(1.25, -.88),
      child: Container(
        width: 290,
        height: 290,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Color(0x332F76B5), Colors.transparent],
          ),
        ),
      ),
    ),
  );
}

(IconData, Color, String) _condition(double temperature) {
  if (temperature >= 30) {
    return (Icons.wb_sunny_rounded, const Color(0xFFFFD17D), 'Hot & sunny');
  }
  if (temperature >= 15) {
    return (Icons.cloud_rounded, const Color(0xFFB7DDF6), 'Mild & cloudy');
  }
  return (Icons.ac_unit_rounded, const Color(0xFF9DD7FF), 'Cold & crisp');
}
