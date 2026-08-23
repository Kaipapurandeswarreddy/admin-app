class HospitalCity {
  HospitalCity({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.radiusKm,
    required this.enabled,
    this.lastFetched,
  });

  final String id;
  final String name;
  final double lat;
  final double lng;
  final double radiusKm;
  final bool enabled;
  final DateTime? lastFetched;

  static HospitalCity fromJSON(Map<String, dynamic> json) {
    final radiusM = (json['radius_m'] as num?)?.toInt() ?? 0;
    final fetched = json['last_fetched'];
    DateTime? lastFetched;
    if (fetched != null && fetched is String) {
      lastFetched = DateTime.tryParse(fetched);
    }
    return HospitalCity(
      id: json['_id']?.toString() ?? "",
      name: json['name']?.toString() ?? "",
      lat: (json['lat'] as num?)?.toDouble() ?? 0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0,
      radiusKm: (json['radius_km'] as num?)?.toDouble() ?? (radiusM / 1000.0),
      enabled: json['enabled'] == true,
      lastFetched: lastFetched,
    );
  }

  Map<String, dynamic> toJSON() => {
        '_id': id,
        'name': name,
        'lat': lat,
        'lng': lng,
        'radius_km': radiusKm,
        'enabled': enabled,
      };

  String get lastFetchedText {
    final f = lastFetched;
    if (f == null) return "Never";
    final local = f.toLocal();
    return "${local.day}-${local.month}-${local.year} ${local.hour}:${local.minute.toString().padLeft(2, '0')}";
  }

  @override
  String toString() => 'HospitalCity(name: $name, lat: $lat, lng: $lng, radiusKm: $radiusKm, enabled: $enabled)';
}
