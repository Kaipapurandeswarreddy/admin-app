import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:admin/utils/utils.dart';
import 'package:admin/models/hospital.dart';
import 'package:admin/models/ambulance_types.dart';

class HomeController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    checkLocationService().then((location) => updateLocation(location)).catchError((error) {
      Fluttertoast.showToast(msg: error.toString());
    });

    // Load Data from Server
    Hospital.fetchAndStore();
    AmbulanceType.fetchAndStore();
  }
}

Future<void> updateLocation(LocationData location) async {
  try {
    final response = await httpPostRequest(
      route: "/admin/details/location/update",
      body: {
        "latitude": location.latitude,
        "longitude": location.longitude,
      },
    );
  } on HTTPException catch (e) {
    Fluttertoast.showToast(msg: e.detail);
  } catch (e) {
    safePrint(e);
    Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
  }
}

Future<LocationData> checkLocationService() async {
  Location location = Location();

  // checking for location access
  PermissionStatus permissionStatus = await location.hasPermission();
  if (permissionStatus == PermissionStatus.deniedForever) {
    throw "Location access denied";
  }
  if (permissionStatus == PermissionStatus.denied) {
    permissionStatus = await location.requestPermission();
    if (permissionStatus != PermissionStatus.granted) {
      throw "Location access denied";
    }
  }

  // checking if location is enabled
  bool serviceEnabled = await location.serviceEnabled();
  if (!serviceEnabled) {
    serviceEnabled = await location.requestService();
    if (!serviceEnabled) {
      throw "Location Service turned off";
    }
  }

  // getting local user location
  final data = await location.getLocation();
  if (data.latitude == null || data.longitude == null) throw "Unable to find location";
  return data;
}
