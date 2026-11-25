class HospitalStaffRole {
  HospitalStaffRole({
    required this.id,
    required this.hospitalId,
    required this.createdByMdId,
    required this.name,
    this.description,
    this.active = true,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String hospitalId;
  final String createdByMdId;
  final String name;
  final String? description;
  final bool active;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  static HospitalStaffRole fromJSON(Map<String, dynamic> json) {
    DateTime? created;
    DateTime? updated;
    if (json['created_at'] != null) {
      created = DateTime.tryParse(json['created_at'].toString());
    }
    if (json['updated_at'] != null) {
      updated = DateTime.tryParse(json['updated_at'].toString());
    }
    return HospitalStaffRole(
      id: json['id']?.toString() ?? "",
      hospitalId: json['hospital_id']?.toString() ?? "",
      createdByMdId: json['created_by_md_id']?.toString() ?? "",
      name: json['name']?.toString() ?? "",
      description: json['description']?.toString(),
      active: json['active'] != false,
      createdAt: created,
      updatedAt: updated,
    );
  }

  Map<String, dynamic> toJSON() {
    return {
      'id': id,
      'hospital_id': hospitalId,
      'created_by_md_id': createdByMdId,
      'name': name,
      'description': description,
      'active': active,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HospitalStaffRole && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
