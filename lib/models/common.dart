import 'package:get/get.dart';
class Location {
  const Location({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  static Location fromJSON(Map<String, dynamic> json) {
    return Location(latitude: json["coordinates"][1], longitude: json["coordinates"][0]);
  }

  Map<String, dynamic> toJSON() {
    return {
      "type": "Point",
      "coordinates": [longitude, latitude],
    };
  }

  @override
  String toString() {
    return 'Location{latitude: $latitude, longitude: $longitude}';
  }
}

class Timing {
  const Timing({required this.start, required this.end});

  final String start;
  final String end;

  static Timing fromJSON(Map<String, dynamic> json) => Timing(start: json["start"], end: json["end"]);

  Map<String, String> toJSON() => {
        "start": start,
        "end": end,
      };

  @override
  String toString() {
    return 'Timing{start: $start, end: $end}';
  }
}


class LocalizedString {
  final Map<String, dynamic> values;
  LocalizedString(this.values);
  
  static LocalizedString fromJSON(dynamic json) {
    if (json is String) return LocalizedString({"en_US": json});
    if (json is Map) return LocalizedString(Map<String, dynamic>.from(json));
    return LocalizedString({"en_US": "----"});
  }
  
  String get tr {
    String currentLang = Get.locale?.toString() ?? 'en_US';
    return values[currentLang] ?? values['en_US'] ?? "----";
  }
  
  dynamic toJSON() => values;
  
  @override
  String toString() => tr;
}
