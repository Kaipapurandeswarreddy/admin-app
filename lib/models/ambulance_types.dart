import 'dart:convert';

import 'package:admin/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AmbulanceType {
  AmbulanceType({
    required this.id,
    required this.name,
    required this.photo,
    required this.baseFare,
    required this.pricingTier,
    required this.helperIncluded,
    required this.otpRequired,
    required this.listingThreshold,
    required this.driverShare,
  });

  final String id;
  final String name;
  final String photo;
  final double baseFare;
  final List<PricingTier> pricingTier;
  final bool helperIncluded;
  final bool otpRequired;
  final double listingThreshold;
  final double driverShare;

  static Future<void> fetchAndStore() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      bool needsFetch = true;
      try {
        final counter = await httpPostRequest(route: "/api/v2/shared/updates/ambulance_types/check", body: {});
        if (prefs.getString("amb_types_counter") == counter) needsFetch = false;
      } catch (_) {}

      if (needsFetch) {
        final response = await httpPostRequest(route: "/api/v2/shared/ambulance/types/list", body: {});
        await prefs.setString("amb_types", jsonEncode(response));
      }
    } catch (e) {
      safePrint("Error fetching ambulance types data: $e");
    }
  }

  static Future<List<AmbulanceType>> loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = List.from(jsonDecode(prefs.getString("amb_types")!));

      final List<AmbulanceType> ambTypes = data.map((d) => fromJSON(d)).toList();
      return ambTypes;
    } catch (e) {
      safePrint("Error loading ambulance data: $e");
      return [];
    }
  }

  static AmbulanceType fromJSON(Map<String, dynamic> json) => AmbulanceType(
        id: json['_id'],
        name: json['name'],
        photo: json['photo'],
        baseFare: (json['base_fare'] as num).toDouble(),
        pricingTier: (json['pricing_tier'] as List).map((e) => PricingTier.fromJSON(e)).toList(),
        helperIncluded: json['helper_included'],
        otpRequired: json['otp_required'],
        listingThreshold: (json['listing_threshold'] as num).toDouble(),
        driverShare: (json['driver_share'] as num).toDouble(),
      );

  Map<String, dynamic> toJSON() => {
        '_id': id,
        'name': name,
        'photo': photo,
        'base_fare': baseFare,
        'pricing_tier': pricingTier.map((p) => p.toJSON()).toList(),
        'helper_included': helperIncluded,
        'otp_required': otpRequired,
        'listing_threshold': listingThreshold,
        'driver_share': driverShare,
      };

  @override
  String toString() {
    return 'AmbulanceType{id: $id, name: $name, baseFare: $baseFare, pricingTier: $pricingTier}';
  }
}

class PricingTier {
  PricingTier({required this.thresholdDistance, required this.costPerKm});

  final double thresholdDistance;
  final double costPerKm;

  static PricingTier fromJSON(Map<String, dynamic> json) => PricingTier(thresholdDistance: (json['threshold_distance'] as num).toDouble(), costPerKm: (json['cost_per_km'] as num).toDouble());

  Map<String, double> toJSON() => {'threshold_distance': thresholdDistance, 'cost_per_km': costPerKm};

  @override
  String toString() {
    return 'PricingTier{thresholdDistance: $thresholdDistance, costPerKm: $costPerKm}';
  }
}
