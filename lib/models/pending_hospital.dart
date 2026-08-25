import 'package:admin/models/common.dart';

class PendingHospital {
  PendingHospital({
    required this.id,
    required this.name,
    required this.address,
    required this.email,
    required this.mdNumber,
    required this.officialNumber,
    required this.city,
    this.location,
    required this.status,
    this.rejectionReason,
    this.mdId,
    this.createdAt,
  });

  final String id;
  final String name;
  final String address;
  final String email;
  final String mdNumber;
  final String officialNumber;
  final String city;
  final Location? location;
  final String status;
  final String? rejectionReason;
  final String? mdId;
  final DateTime? createdAt;

  static PendingHospital fromJSON(Map<String, dynamic> json) {
    Location? loc;
    if (json['location'] != null) {
      try {
        loc = Location.fromJSON(json['location']);
      } catch (_) {}
    }
    DateTime? created;
    if (json['created_at'] != null) {
      created = DateTime.tryParse(json['created_at'].toString());
    }
    return PendingHospital(
      id: json['_id']?.toString() ?? "",
      name: json['name']?.toString() ?? "",
      address: json['address']?.toString() ?? "",
      email: json['email']?.toString() ?? "",
      mdNumber: json['md_number']?.toString() ?? "",
      officialNumber: json['official_number']?.toString() ?? "",
      city: json['city']?.toString() ?? "",
      location: loc,
      status: json['status']?.toString() ?? "pending",
      rejectionReason: json['rejection_reason']?.toString(),
      mdId: json['md_id']?.toString(),
      createdAt: created,
    );
  }
}
