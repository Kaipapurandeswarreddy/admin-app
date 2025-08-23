import 'common.dart';

class Ride {
  final String id;
  final String userId;
  String? ambTypeId;
  Location pickup;
  String pickupAddress;
  Location drop;
  String dropAddress;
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
    return Ride(
      id: json['_id'],
      userId: json['user_id'],
      ambTypeId: json['amb_type_id'],
      pickup: Location.fromJSON(json['pickup']),
      pickupAddress: json['pickup_address'],
      drop: Location.fromJSON(json['drop']),
      dropAddress: json['drop_address'],
      distance: json['distance'],
      cost: json['cost'],
      driverId: json['driver_id'],
      hospitalId: json['hospital_id'],
      paymentId: json['payment_id'],
      paymentMode: json['payment_mode'],
      time: json['time'] != null ? Timing.fromJSON(json['time']) : null,
      createdAt: DateTime.parse(json['created_at'] + "Z"),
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
