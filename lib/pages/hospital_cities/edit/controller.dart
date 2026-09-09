import 'package:admin/models/hospital_city.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:location/location.dart';

class HospitalCityEditController extends GetxController {
  final nameController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final radiusController = TextEditingController();
  final capController = TextEditingController();

  final enabled = true.obs;

  void prefill(HospitalCity city) {
    nameController.text = city.name;
    latitudeController.text = city.lat.toString();
    longitudeController.text = city.lng.toString();
    radiusController.text = city.radiusKm.toString();
    capController.text = city.maxPerCategory.toString();
    enabled.value = city.enabled;
  }

  Future<void> handleSubmit(String cityID) async {
    if (await _checkInvalidInputs()) return;

    final radius = double.tryParse(radiusController.text) ?? 0;
    final cap = int.tryParse(capController.text) ?? 40;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/admin/hospital/cities/update",
        body: {
          "_id": cityID,
          "name": nameController.text.trim(),
          "lat": double.parse(latitudeController.text),
          "lng": double.parse(longitudeController.text),
          "radius_km": radius,
          "max_per_category": cap,
          "enabled": enabled.value,
        },
      );
      Get.back(result: "updated");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<bool> _checkInvalidInputs() async {
    if (nameController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "City name is required");
      return true;
    }
    final lat = double.tryParse(latitudeController.text);
    if (lat == null || lat < -90 || lat > 90) {
      Fluttertoast.showToast(msg: "Invalid latitude");
      return true;
    }
    final lng = double.tryParse(longitudeController.text);
    if (lng == null || lng < -180 || lng > 180) {
      Fluttertoast.showToast(msg: "Invalid longitude");
      return true;
    }
    final radius = double.tryParse(radiusController.text);
    if (radius == null || radius <= 0) {
      Fluttertoast.showToast(msg: "Enter a valid radius (km)");
      return true;
    }
    final cap = int.tryParse(capController.text);
    if (cap == null || cap < 5 || cap > 60) {
      Fluttertoast.showToast(msg: "Cap must be 5-60 per category");
      return true;
    }
    return false;
  }

  Future<void> fillCurrentLocation() async {
    try {
      Location location = Location();

      PermissionStatus permissionStatus = await location.requestPermission();
      if (!(permissionStatus == PermissionStatus.granted || permissionStatus == PermissionStatus.grantedLimited)) {
        Fluttertoast.showToast(msg: "Location permission denied!!");
        return;
      }

      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          Fluttertoast.showToast(msg: "Location Service turned off");
          return;
        }
      }

      final data = await location.getLocation();
      if (data.latitude == null || data.longitude == null) throw "Unable to find location";
      latitudeController.text = data.latitude!.toString();
      longitudeController.text = data.longitude!.toString();
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Couldn't fetch location!!");
    }
  }
}
