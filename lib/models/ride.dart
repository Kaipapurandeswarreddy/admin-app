import 'common.dart';

class Ride {
  final String id;
  final String userId;
  String? ambTypeId;
  Location pickup;
  LocalizedString pickupAddress;
  Location drop;
  LocalizedString dropAddress;
  double distance;
  double? cost;
  String? driverId;
  String? hospitalId;
  String? paymentId;
  String paymentMode;
  Timing? time;
  DateTime createdAt;

  Ride({
    required this.id,
    required this.userId,
    this.ambTypeId,
    required this.pickup,
    required this.pickupAddress,
    required this.drop,
    required this.dropAddress,
    required this.distance,
    this.cost,
    this.driverId,
    this.hospitalId,
    this.paymentId,
    required this.paymentMode,
    this.time,
    required this.createdAt,
  });

  static Ride fromJSON(Map<String, dynamic> json) {
    final timeJson = json['time'];
    final routeJson = json['route'];
    final fareJson = json['fare'];

    DateTime createdAt;
    if (timeJson is Map<String, dynamic> && timeJson['created_at'] != null) {
      final raw = timeJson['created_at'] as String;
      createdAt = raw.endsWith('Z') ? DateTime.parse(raw) : DateTime.parse(raw + 'Z');
    } else {
      final raw = json['created_at'] as String;
      createdAt = raw.endsWith('Z') ? DateTime.parse(raw) : DateTime.parse(raw + 'Z');
    }

    return Ride(
      id: json['_id'],
      userId: json['user_id'],
      ambTypeId: json['amb_type_id'],
      pickup: Location.fromJSON(json['pickup']),
      pickupAddress: LocalizedString.fromJSON(json['pickup_address']),
      drop: Location.fromJSON(json['drop']),
      dropAddress: LocalizedString.fromJSON(json['drop_address']),
      distance: routeJson is Map<String, dynamic> ? (routeJson['distance_km'] ?? 0).toDouble() : (json['distance'] ?? 0).toDouble(),
      cost: fareJson is Map<String, dynamic> ? (fareJson['total'] as num?)?.toDouble() : (json['cost'] as num?)?.toDouble(),
      driverId: json['driver_id'],
      hospitalId: json['hospital_id'],
      paymentId: json['payment_id'],
      paymentMode: json['payment_mode'],
      time: timeJson is Map<String, dynamic> ? Timing.fromJSON(timeJson) : null,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJSON() {
    return {
      '_id': id,
      'user_id': userId,
      'amb_type_id': ambTypeId,
      'pickup': pickup.toJSON(),
      'drop': drop.toJSON(),
      'distance': distance,
      'cost': cost,
      'driver_id': driverId,
      'hospital_id': hospitalId,
      'payment_id': paymentId,
      'payment_mode': paymentMode,
      'time': time?.toJSON(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
