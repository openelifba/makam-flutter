class Country {
  final String id;
  final String name;
  final String nameEn;

  const Country({
    required this.id,
    required this.name,
    required this.nameEn,
  });

  factory Country.fromJson(Map<String, dynamic> json) => Country(
        id: json['id'] as String,
        name: json['name'] as String,
        nameEn: json['nameEn'] as String,
      );
}

class City {
  final String id;
  final String name;
  final String nameEn;

  const City({
    required this.id,
    required this.name,
    required this.nameEn,
  });

  factory City.fromJson(Map<String, dynamic> json) => City(
        id: json['id'] as String,
        name: json['name'] as String,
        nameEn: json['nameEn'] as String,
      );
}

class District {
  final String id;
  final String name;
  final String nameEn;
  final double? latitude;
  final double? longitude;

  const District({
    required this.id,
    required this.name,
    required this.nameEn,
    this.latitude,
    this.longitude,
  });

  factory District.fromJson(Map<String, dynamic> json) => District(
        id: json['id'] as String,
        name: json['name'] as String,
        nameEn: json['nameEn'] as String,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
      );
}
