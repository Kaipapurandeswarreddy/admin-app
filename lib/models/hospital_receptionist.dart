class HospitalReceptionist {
  HospitalReceptionist({
    required this.id,
    required this.username,
    required this.name,
    this.mobile,
    required this.active,
    this.createdAt,
  });

  final String id;
  final String username;
  final String name;
  final String? mobile;
  final bool active;
  final DateTime? createdAt;

  static HospitalReceptionist fromJSON(Map<String, dynamic> json) {
    DateTime? created;
    if (json['created_at'] != null) {
      created = DateTime.tryParse(json['created_at'].toString());
    }
    return HospitalReceptionist(
      id: json['_id']?.toString() ?? "",
      username: json['username']?.toString() ?? "",
      name: json['name']?.toString() ?? "",
      mobile: json['mobile']?.toString(),
      active: json['active'] == true,
      createdAt: created,
    );
  }
}
