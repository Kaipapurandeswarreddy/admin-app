import 'common.dart';

class User {
  User({required this.id, required this.mobile, required this.name, this.location});

  final String id;
  final String mobile;
  final String name;
  Location? location;

  static User fromJSON(Map<String, dynamic> json) => User(
        id: json["_id"],
        mobile: json["mobile"],
        name: json["name"],
        location: json["location"] != null ? Location.fromJSON(json["location"]) : null,
      );

  Map<String, dynamic> toJSON() => {
        "_id": id,
        "mobile": mobile,
        "name": name,
        "location": location?.toJSON(),
      };
}
