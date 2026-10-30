import 'common.dart';

class UnverifiedDriver {
  UnverifiedDriver(
      {required this.id,
      required this.mobile,
      required this.name,
      required this.underProgress,
      this.errorMessage,
      this.portraitImage,
      this.poiImage,
      this.dlImage,
      this.rcImage,
      this.ambFront,
      this.ambInside,
      this.location,
      this.fcmToken,
      this.jwtToken});

  final String id;
  final String mobile;
  final String name;
  bool underProgress;
  String? errorMessage;
  String? portraitImage;
  String? poiImage;
  String? dlImage;
  String? rcImage;
  String? ambFront;
  String? ambInside;
  Location? location;
  String? fcmToken;
  String? jwtToken;

  static UnverifiedDriver fromJSON(Map<String, dynamic> json) => UnverifiedDriver(
        id: json["_id"] ?? json["id"] ?? "",
        mobile: json["mobile"] ?? "",
        name: json["name"] ?? "",
        underProgress: json["under_progress"] ?? false,
        errorMessage: json["error_message"],
        portraitImage: json["portrait_image"] ?? json["photo"],
        poiImage: json["poi_image"],
        dlImage: json["dl_image"],
        rcImage: json["rc_image"],
        ambFront: json["amb_front"],
        ambInside: json["amb_inside"],
        location: json["location"] != null ? Location.fromJSON(json["location"]) : null,
        fcmToken: json["fcm_token"],
        jwtToken: json["jwt_token"],
      );

  Map<String, dynamic> toJSON() => {
        "_id": id,
        "mobile": mobile,
        "name": name,
        "under_progress": underProgress,
        "error_message": errorMessage,
        "portrait_image": portraitImage,
        "poi_image": poiImage,
        "dl_image": dlImage,
        "rc_image": rcImage,
        "amb_front": ambFront,
        "amb_inside": ambInside,
        "location": location?.toJSON(),
        "fcm_token": fcmToken,
        "jwt_token": jwtToken,
      };

  @override
  String toString() {
    return 'UnverifiedDriver{id: $id, mobile: $mobile, name: $name, underProgress: $underProgress, errorMessage: $errorMessage, location: $location, fcm: $fcmToken, jwt: $jwtToken}';
  }
}
