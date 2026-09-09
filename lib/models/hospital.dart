import 'dart:convert';

import 'package:admin/models/common.dart';
import 'package:admin/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Hospital {
  Hospital(
      {required this.id,
      required this.name,
      required this.location,
      required this.city,
      required this.address,
      required this.timing,
      required this.services,
      required this.alwaysOpen,
      this.hospitalType = '',
      this.category = 'non_emergency',
      this.source = 'admin'});

  final String id;
  final LocalizedString name;
  final Location location;
  final LocalizedString city;
  final LocalizedString address;
  final Timing timing;
  final bool alwaysOpen;
  final List<String> services;
  final String hospitalType;
  final String category;
  final String source;

  bool get isEmergency => category == 'emergency';
  bool get isSeeded => source == 'google';

  static Future<void> fetchAndStore() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final counter = await httpPostRequest(route: "/api/v2/shared/updates/hospitals/check", body: {});
      if (prefs.getString("hospitals_counter") == counter) return;

      final response = await httpPostRequest(route: "/api/v2/shared/hospitals/list", body: {});
      await prefs.setString("hospitals", jsonEncode(response));
      await prefs.setString("hospitals_counter", counter);
    } catch (e) {
      safePrint("Error fetching hospital data: $e");
    }
  }

  static Future<List<Hospital>> loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = List.from(jsonDecode(prefs.getString("hospitals")!));

      final List<Hospital> hospitals = data.map((d) => fromJSON(d)).toList();
      return hospitals;
    } catch (e) {
      safePrint("Error loading hospital data: $e");
      return [];
    }
  }

  static Hospital fromJSON(Map<String, dynamic> json) => Hospital(
        id: json['_id'],
        name: LocalizedString.fromJSON(json['name']),
        location: Location.fromJSON(json['location']),
        city: LocalizedString.fromJSON(json['city']),
        address: LocalizedString.fromJSON(json['address']),
        timing: Timing.fromJSON(json['timing']),
        alwaysOpen: json["always_open"],
        services: List<String>.from(json['services']),
        hospitalType: json['hospital_type'] ?? '',
        category: json['category'] ?? 'non_emergency',
        source: json['source'] ?? 'admin',
      );

  Map<String, dynamic> toJSON() => {
        '_id': id,
        'name': name.toJSON(),
        'location': location.toJSON(),
        'city': city.toJSON(),
        'address': address.toJSON(),
        'timing': timing.toJSON(),
        'always_open': alwaysOpen,
        'services': services,
        'hospital_type': hospitalType,
        'category': category,
        'source': source,
      };

  @override
  String toString() {
    return 'Hospital(id:$id, name: $name, location: $location, address: $address, timing: $timing, services: $services)';
  }
}
