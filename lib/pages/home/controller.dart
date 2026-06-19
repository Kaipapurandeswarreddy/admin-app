import 'package:admin/models/ambulance_types.dart';
import 'package:admin/models/common.dart' as models;
import 'package:admin/utils/utils.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:location/location.dart';

class HomeController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await checkLocationService().then((location) => updateLocation(location)).catchError((error) {
        Fluttertoast.showToast(msg: error.toString());
      });
      await updateFcmToken();
      await checkOverlayPermission();
      AmbulanceType.fetchAndStore();
    });
  }

  Future<void> checkOverlayPermission() async {
    const platform = MethodChannel('ambigo_admin/permissions');
    try {
      final bool hasPermission = await platform.invokeMethod('canDrawOverlays');
      if (!hasPermission) {
        await platform.invokeMethod('requestOverlayPermission');
      }
    } on PlatformException catch (e) {
      safePrint("Failed to check overlay permission: '${e.message}'.");
    }
  }
}

Future<void> updateFcmToken() async {
  try {
    await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true);
    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken != null) {
      await httpPostRequest(
        route: "/api/admin/details/fcm/update",
        body: {
          "fcm_token": fcmToken,
        },
      );
    } else {
      throw Exception("Error fetching fcm token");
    }
  } on HTTPException catch (e) {
    Fluttertoast.showToast(msg: e.detail);
  } catch (e) {
    safePrint(e);
    Fluttertoast.showToast(msg: "Please enable notifications!!");
  }
}

Future<void> updateLocation(LocationData location) async {
  try {
    await httpPostRequest(
      route: "/api/admin/details/location/update",
      body: models.Location(latitude: location.latitude!, longitude: location.longitude!).toJSON(),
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
