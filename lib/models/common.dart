

class Location {
  const Location({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  static Location fromJSON(Map<String, dynamic> json) => Location(latitude: json["latitude"], longitude: json["longitude"]);

  Map<String, double> toJSON() => {
    "latitude": latitude,
    "longitude": longitude,
  };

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