import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:location/location.dart';

final nameRegEx = RegExp(r"\b([a-zA-Z. ']+ *)+");
// final addressRegEx = RegExp(r"/[0-9]+\s*([a-zA-Z]+\s*[a-zA-Z]+\s)*[0-9]*/");
final latitudeRegex = RegExp(r"^-?([0-8]?[0-9]|90)(\.[0-9]{1,10})$");
final longitudeRegex = RegExp(r"^-?([0-9]{1,2}|1[0-7][0-9]|180)(\.[0-9]{1,10})$");

class HospitalEditController extends GetxController {
  final nameController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();

  List<String> selectedSpecialisations = [];
  String openingTime = "";
  String closingTime = "";
  final alwaysOpen = false.obs;

  Future<void> handleSubmit(String hospitalID) async {
    if (await _checkInvalidInputs()) return;

    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(
        route: "/api/admin/hospital/update",
        body: {
          "_id": hospitalID,
          "name": nameController.text,
          "location": {
            "type": "Point",
            "coordinates": [double.parse(longitudeController.text), double.parse(latitudeController.text)],
          },
          "city": cityController.text,
          "address": addressController.text,
          "timing": {
            "start": openingTime,
            "end": closingTime,
          },
          "always_open": alwaysOpen.value,
          "services": selectedSpecialisations,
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
    if (!nameRegEx.hasMatch(nameController.text)) {
      Fluttertoast.showToast(msg: "Invalid name!!");
      return true;
    }
    if (selectedSpecialisations.isEmpty) {
      Fluttertoast.showToast(msg: "No specialisation selected");
      return true;
    }
    if (cityController.text == "") {
      Fluttertoast.showToast(msg: "Select a city");
      return true;
    }
    if (addressController.text == "") {
      Fluttertoast.showToast(msg: "Invalid address");
      return true;
    }
    if (!latitudeRegex.hasMatch(latitudeController.text)) {
      Fluttertoast.showToast(msg: "Invalid latitude");
      return true;
    }
    if (!longitudeRegex.hasMatch(longitudeController.text)) {
      Fluttertoast.showToast(msg: "Invalid longitude");
      return true;
    }
    if (openingTime == "") {
      Fluttertoast.showToast(msg: "Select the opening time");
      return true;
    }
    if (closingTime == "") {
      Fluttertoast.showToast(msg: "Select the closing time");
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
      latitudeController.text = data.latitude.toString();
      longitudeController.text = data.longitude.toString();
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Couldn't fetch location!!");
    }
  }
}
