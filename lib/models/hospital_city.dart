class HospitalCity {
  HospitalCity({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.radiusKm,
    required this.enabled,
    this.lastFetched,
    this.maxPerCategory = 40,
  });

  final String id;
  final String name;
  final double lat;
  final double lng;
  final double radiusKm;
  final bool enabled;
  final DateTime? lastFetched;
  final int maxPerCategory;

  static HospitalCity fromJSON(Map<String, dynamic> json) {
    final radiusM = (json['radius_m'] as num?)?.toInt() ?? 0;
    final fetched = json['last_fetched'];
    DateTime? lastFetched;
    if (fetched != null && fetched is String) {
      lastFetched = DateTime.tryParse(fetched);
    }
    final capRaw = json['max_per_category'] ?? json['maxPerCategory'];
    int cap = 40;
    if (capRaw is num) cap = capRaw.toInt();
    if (cap < 5) cap = 40;
    if (cap > 60) cap = 60;
    return HospitalCity(
      id: json['_id']?.toString() ?? "",
      name: json['name']?.toString() ?? "",
      lat: (json['lat'] as num?)?.toDouble() ?? 0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0,
      radiusKm: (json['radius_km'] as num?)?.toDouble() ?? (radiusM / 1000.0),
      enabled: json['enabled'] == true,
      lastFetched: lastFetched,
      maxPerCategory: cap,
    );
  }

  Map<String, dynamic> toJSON() => {
        '_id': id,
        'name': name,
        'lat': lat,
        'lng': lng,
        'radius_km': radiusKm,
        'max_per_category': maxPerCategory,
        'enabled': enabled,
      };

  String get lastFetchedText {
    final f = lastFetched;
    if (f == null) return "Never";
    final local = f.toLocal();
    return "${local.day}-${local.month}-${local.year} ${local.hour}:${local.minute.toString().padLeft(2, '0')}";
  }

  @override
  String toString() => 'HospitalCity(name: $name, lat: $lat, lng: $lng, radiusKm: $radiusKm, maxPerCategory: $maxPerCategory, enabled: $enabled)';
}
