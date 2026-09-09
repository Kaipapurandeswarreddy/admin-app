class HospitalMD {
  HospitalMD({
    required this.id,
    this.hospitalPendingId,
    this.hospitalId,
    required this.name,
    required this.email,
    required this.mobile,
    required this.officialNumber,
    this.username,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String? hospitalPendingId;
  final String? hospitalId;
  final String name;
  final String email;
  final String mobile;
  final String officialNumber;
  final String? username;
  final String status;
  final DateTime? createdAt;

  bool get isBanned => status == "banned";
  bool get isActive => status == "active";
  bool get isPending => status == "pending";

  static HospitalMD fromJSON(Map<String, dynamic> json) {
    DateTime? created;
    if (json['created_at'] != null) {
      created = DateTime.tryParse(json['created_at'].toString());
    }
    return HospitalMD(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? "",
      hospitalPendingId: json['hospital_pending_id']?.toString(),
      hospitalId: json['hospital_id']?.toString(),
      name: json['name']?.toString() ?? "",
      email: json['email']?.toString() ?? "",
      mobile: json['mobile']?.toString() ?? "",
      officialNumber: json['official_number']?.toString() ?? "",
      username: json['username']?.toString(),
      status: json['status']?.toString() ?? "pending",
      createdAt: created,
    );
  }
}
