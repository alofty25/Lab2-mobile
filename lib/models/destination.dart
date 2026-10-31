class Destination {
  final String name;
  final String capital;
  final String region;
  final int population;
  final String flagUrl;

  const Destination({
    required this.name,
    required this.capital,
    required this.region,
    required this.population,
    required this.flagUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'capital': capital,
      'region': region,
      'population': population,
      'flagUrl': flagUrl,
    };
  }

  factory Destination.fromMap(Map<String, dynamic> map) {
    return Destination(
      name: (map['name'] ?? '') as String,
      capital: (map['capital'] ?? 'N/A') as String,
      region: (map['region'] ?? '') as String,
      population: (map['population'] ?? 0) as int,
      flagUrl: (map['flagUrl'] ?? '') as String,
    );
  }

  factory Destination.fromJson(Map<String, dynamic> json) {
    String capitalValue = 'N/A';
    if (json['capital'] != null) {
      if (json['capital'] is String && (json['capital'] as String).trim().isNotEmpty) {
        capitalValue = json['capital'] as String;
      } else if (json['capital'] is List && (json['capital'] as List).isNotEmpty) {
        final firstCap = (json['capital'] as List).first.toString();
        if (firstCap.trim().isNotEmpty) {
          capitalValue = firstCap;
        }
      }
    }

    final code = (json['alpha2Code'] ?? json['cca2'] ?? 'un').toString().toLowerCase();
    final flagUrl = 'https://flagcdn.com/w80/$code.png';

    return Destination(
      name: (json['name'] ?? '') as String,
      capital: capitalValue,
      region: (json['region'] ?? '') as String,
      population: (json['population'] ?? 0) as int,
      flagUrl: flagUrl,
    );
  }
}
