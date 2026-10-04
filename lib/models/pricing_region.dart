import 'package:admin/models/ambulance_types.dart';

class PricingRegion {
  PricingRegion({
    required this.id,
    required this.name,
    required this.osmType,
    required this.osmId,
    required this.displayName,
    required this.cellCount,
    required this.cellRes,
    this.fetchedAt,
    this.level = '',
    this.parentId = '',
    this.source = '',
  });

  final String id;
  final String name;
  final String osmType;
  final int osmId;
  final String displayName;
  final int cellCount;
  final int cellRes;
  final DateTime? fetchedAt;
  final String level;
  final String parentId;
  final String source;

  static PricingRegion fromJSON(Map<String, dynamic> json) {
    final cells = json['cells'] as List? ?? [];
    DateTime? fetched;
    final f = json['fetched_at'];
    if (f is String) fetched = DateTime.tryParse(f);
    return PricingRegion(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      osmType: json['osm_type']?.toString() ?? '',
      osmId: (json['osm_id'] as num?)?.toInt() ?? 0,
      displayName: json['display_name']?.toString() ?? '',
      cellCount: cells.length,
      cellRes: (json['cell_res'] as num?)?.toInt() ?? 7,
      fetchedAt: fetched,
      level: json['level']?.toString() ?? '',
      parentId: json['parent_id']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
    );
  }

  bool get isCircle => level == 'circle' || (osmId == 0 && (level.isEmpty));

  @override
  String toString() => 'PricingRegion(name: $name, display: $displayName, cells: $cellCount)';
}

class RegionPrice {
  RegionPrice({
    required this.regionId,
    required this.ambTypeId,
    required this.baseFare,
    required this.pricingTier,
    required this.driverShare,
    required this.listingThreshold,
    required this.helperIncluded,
    required this.otpRequired,
  });

  final String regionId;
  final String ambTypeId;
  double baseFare;
  List<PricingTier> pricingTier;
  double driverShare;
  double listingThreshold;
  bool helperIncluded;
  bool otpRequired;

  static RegionPrice fromAmbulance(String regionId, AmbulanceType t) => RegionPrice(
        regionId: regionId,
        ambTypeId: t.id,
        baseFare: t.baseFare,
        pricingTier: List.of(t.pricingTier),
        driverShare: t.driverShare,
        listingThreshold: t.listingThreshold,
        helperIncluded: t.helperIncluded,
        otpRequired: t.otpRequired,
      );

  static RegionPrice fromJSON(Map<String, dynamic> json) => RegionPrice(
        regionId: json['region_id']?.toString() ?? '',
        ambTypeId: json['amb_type_id']?.toString() ?? '',
        baseFare: (json['base_fare'] as num?)?.toDouble() ?? 0,
        pricingTier: ((json['pricing_tier'] as List?) ?? []).map((e) => PricingTier.fromJSON(Map<String, dynamic>.from(e))).toList(),
        driverShare: (json['driver_share'] as num?)?.toDouble() ?? 50,
        listingThreshold: (json['listing_threshold'] as num?)?.toDouble() ?? 10,
        helperIncluded: json['helper_included'] == true,
        otpRequired: json['otp_required'] == true,
      );

  Map<String, dynamic> toJSON() => {
        'region_id': regionId,
        'amb_type_id': ambTypeId,
        'base_fare': baseFare,
        'pricing_tier': pricingTier.map((p) => p.toJSON()).toList(),
        'driver_share': driverShare,
        'listing_threshold': listingThreshold,
        'helper_included': helperIncluded,
        'otp_required': otpRequired,
      };
}
