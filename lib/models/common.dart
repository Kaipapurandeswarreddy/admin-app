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
