import 'common.dart';

class VerifiedDriver {
  VerifiedDriver({
    required this.id,
    required this.mobile,
    required this.name,
    required this.photo,
    required this.vehicleType,
    required this.vehicleRegistration,
    this.details,
    this.location,
  });

  final String id;
  final String mobile;
  final String name;
  String photo;
  String vehicleType;
  String vehicleRegistration;
  DriverDetails? details;
  Location? location;

  static VerifiedDriver fromJSON(Map<String, dynamic> json) => VerifiedDriver(
        id: json["_id"] ?? json["id"] ?? "",
        mobile: json["mobile"] ?? "",
        name: json["name"] ?? "",
        photo: json["photo"] ?? json["portrait_image"] ?? "",
        vehicleType: json["vehicle_type"] ?? "",
        vehicleRegistration: json["vehicle_registration"] ?? "",
        details: json["details"] != null ? DriverDetails.fromJSON(json["details"]) : null,
        location: json["location"] != null ? Location.fromJSON(json["location"]) : null,
      );

  Map<String, dynamic> toJSON() => {
        "_id": id,
        "mobile": mobile,
        "name": name,
        "photo": photo,
        "vehicle_type": vehicleType,
        "vehicle_registration": vehicleRegistration,
        "details": details?.toJSON(),
        "location": location?.toJSON(),
      };
}

class DriverDetails {
  DriverDetails({
    required this.poiImage,
    required this.rcNumber,
    required this.rcImage,
    required this.dlNumber,
    required this.dlImage,
    this.ambFront = "",
    this.ambInside = "",
  });

  String poiImage;
  String rcNumber;
  String rcImage;
  String dlNumber;
  String dlImage;
  String ambFront;
  String ambInside;

  static DriverDetails fromJSON(Map<String, dynamic> json) => DriverDetails(
        poiImage: json["poi_image"] ?? "",
        rcNumber: json["rc_number"] ?? "",
        rcImage: json["rc_image"] ?? "",
        dlNumber: json["dl_number"] ?? "",
        dlImage: json["dl_image"] ?? "",
        ambFront: json["amb_front"] ?? "",
        ambInside: json["amb_inside"] ?? "",
      );

  Map<String, String> toJSON() => {
        "poi_image": poiImage,
        "rc_number": rcNumber,
        "rc_image": rcImage,
        "dl_number": dlNumber,
        "dl_image": dlImage,
        "amb_front": ambFront,
        "amb_inside": ambInside,
      };
}
