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

      final counter = await httpPostRequest(route: "/api/data/ambulance/types/updates/check", body: {});
      if (prefs.getString("amb_types_counter") == counter) return;

      final response = await httpPostRequest(route: "/api/data/ambulance/types/list", body: {});
      await prefs.setString("amb_types", jsonEncode(response));
      await prefs.setString("amb_types_counter", counter);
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
        baseFare: json['base_fare'],
        pricingTier: List.from(json['pricing_tier']).map((e) => PricingTier.fromJSON(e)).toList(),
        helperIncluded: json['helper_included'],
        otpRequired: json['otp_required'],
        listingThreshold: json['listing_threshold'],
        driverShare: json['driver_share'],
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

  static PricingTier fromJSON(Map<String, dynamic> json) => PricingTier(thresholdDistance: json['threshold_distance'], costPerKm: json['cost_per_km']);

  Map<String, double> toJSON() => {'threshold_distance': thresholdDistance, 'cost_per_km': costPerKm};

  @override
  String toString() {
    return 'PricingTier{thresholdDistance: $thresholdDistance, costPerKm: $costPerKm}';
  }
}
