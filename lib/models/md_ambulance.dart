class MDAmbulanceDriver {
  MDAmbulanceDriver({
    required this.id,
    required this.ambulanceId,
    required this.mobile,
    required this.active,
  });

  final String id;
  final String ambulanceId;
  final String mobile;
  final bool active;

  static MDAmbulanceDriver fromJSON(Map<String, dynamic> json) {
    return MDAmbulanceDriver(
      id: json['_id']?.toString() ?? "",
      ambulanceId: json['ambulance_id']?.toString() ?? "",
      mobile: json['driver_mobile']?.toString() ?? "",
      active: json['active'] == true,
    );
  }
}

class MDAmbulance {
  MDAmbulance({required this.id, required this.label, required this.drivers});

  final String id;
  final String label;
  final List<MDAmbulanceDriver> drivers;

  static MDAmbulance fromJSON(Map<String, dynamic> json) {
    final rawDrivers = json['drivers'] as List? ?? [];
    return MDAmbulance(
      id: json['_id']?.toString() ?? "",
      label: json['label']?.toString() ?? "",
      drivers: rawDrivers.map((e) => MDAmbulanceDriver.fromJSON(Map<String, dynamic>.from(e as Map))).toList(),
    );
  }
}
