class HospitalReceptionist {
  HospitalReceptionist({
    required this.id,
    required this.username,
    required this.name,
    this.mobile,
    this.email,
    required this.active,
    this.status,
    this.mustChangePassword = false,
    this.createdAt,
    this.role = "Staff",
    this.roleId,
  });

  final String id;
  final String username;
  final String name;
  final String? mobile;
  final String? email;
  final bool active;
  final String? status;
  final bool mustChangePassword;
  final DateTime? createdAt;
  final String role;
  final String? roleId;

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
      email: json['email']?.toString(),
      active: json['active'] == true,
      status: json['status']?.toString() ?? (json['active'] == true ? "active" : "invited"),
      mustChangePassword: json['must_change_password'] == true,
      createdAt: created,
      role: json['role']?.toString() ?? "Staff",
      roleId: json['role_id']?.toString(),
    );
  }
}
