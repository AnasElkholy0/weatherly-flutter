class City {
  const City({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;

  static const supported = <City>[
    City(name: 'Cairo', latitude: 30.04, longitude: 31.24),
    City(name: 'Amman', latitude: 31.95, longitude: 35.93),
    City(name: 'Riyadh', latitude: 24.71, longitude: 46.68),
    City(name: 'Dubai', latitude: 25.20, longitude: 55.27),
    City(name: 'London', latitude: 51.51, longitude: -0.13),
  ];

  @override
  bool operator ==(Object other) =>
      other is City &&
      other.name == name &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(name, latitude, longitude);
}
