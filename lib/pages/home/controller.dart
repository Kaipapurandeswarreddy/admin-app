import 'dart:convert';
import 'dart:io';

import 'package:admin/models/ambulance_types.dart';
import 'package:admin/models/common.dart' as models;
import 'package:admin/utils/utils.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';

String? _getRoleFromToken(String token) {
  try {
    final parts = token.split(".");
    if (parts.length != 3) return null;
    String body = parts[1].replaceAll('-', '+').replaceAll('_', '/');
    switch (body.length % 4) {
      case 0:
        break;
      case 1:
        body += '===';
        break;
      case 2:
        body += '==';
        break;
      case 3:
        body += '=';
        break;
    }
    final payload = utf8.decode(base64.decode(body));
    final data = jsonDecode(payload);
    return data["role"]?.toString();
  } catch (_) {
    return null;
  }
}

class HomeController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Skip admin-only calls for hospital MD
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final role = token != null ? _getRoleFromToken(token) : null;
      final isHospitalMD = role == "hospital_md";
      if (!isHospitalMD) {
        await checkLocationService().then((location) => updateLocation(location)).catchError((error) {
          Fluttertoast.showToast(msg: error.toString());
        });
        await updateFcmToken();
      } else {
        // MD still needs ambulance types for any shared UI, but skip admin profile updates
        AmbulanceType.fetchAndStore();
        return;
      }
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
    final prefsRole = await SharedPreferences.getInstance();
    final tokenRole = prefsRole.getString("access_token");
    if (tokenRole == null) return;
    // Skip for hospital MD — admin profile endpoint is admin-only
    if (_getRoleFromToken(tokenRole) == "hospital_md") return;
    if (Platform.isIOS) {
      final settings = await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true);
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      String? apnsToken = await FirebaseMessaging.instance.getAPNSToken();
      if (apnsToken == null) {
        for (var i = 0; i < 6 && apnsToken == null; i++) {
          await Future.delayed(const Duration(milliseconds: 500));
          apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        }
      }
      if (apnsToken == null) return;
    } else {
      await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true);
    }
    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken != null && fcmToken.isNotEmpty) {
      await httpPostRequest(
        route: "/api/v2/admin/profile/fcm",
        body: {
          "fcm_token": fcmToken,
        },
      );
    }
  } catch (e) {
    safePrint(e);
  }
}

Future<void> updateLocation(LocationData location) async {
  try {
    final prefsRole = await SharedPreferences.getInstance();
    final tokenRole = prefsRole.getString("access_token");
    if (tokenRole != null && _getRoleFromToken(tokenRole) == "hospital_md") return;
    await httpPostRequest(
      route: "/api/v2/admin/profile/location",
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
