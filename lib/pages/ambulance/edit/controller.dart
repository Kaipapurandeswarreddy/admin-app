import 'dart:convert';
import 'dart:typed_data';

import 'package:admin/models/ambulance_types.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

final nameRegEx = RegExp(r"\b([a-zA-Z. ']+ *)+");
final decimalRegex = RegExp(r"^\d*\.?\d*$");

class AmbulanceEditController extends GetxController {
  final nameController = TextEditingController();
  final imageData = Rx<Uint8List?>(null);
  final baseFareController = TextEditingController();
  final firstFareController = TextEditingController();
  final secondFareController = TextEditingController();
  final thirdFareController = TextEditingController();
  final fourthFareController = TextEditingController();

  Future<void> handleSubmit(String id) async {
    if (checkInvalidInputs()) return;

    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(
        route: "/admin/ambulance/types/update",
        body: {
          "_id": id,
          "name": nameController.text,
          "photo": base64Encode(imageData.value!),
          "base_fare": baseFareController.text,
          "pricing_tier": [
            {
              "threshold_distance": 3,
              "cost_per_km": firstFareController.text,
            },
            {
              "threshold_distance": 10,
              "cost_per_km": secondFareController.text,
            },
            {
              "threshold_distance": 30,
              "cost_per_km": thirdFareController.text,
            },
            {
              "threshold_distance": 1000,
              "cost_per_km": fourthFareController.text,
            },
          ],
        },
      );
      await AmbulanceType.fetchAndStore();
      Get.back();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  bool checkInvalidInputs() {
    if (!nameRegEx.hasMatch(nameController.text)) {
      Fluttertoast.showToast(msg: "Invalid name");
      return true;
    }
    if (imageData.value == null) {
      Fluttertoast.showToast(msg: "Please select a image.");
      return true;
    }
    if (!decimalRegex.hasMatch(baseFareController.text)) {
      Fluttertoast.showToast(msg: "Invalid Base fare");
      return true;
    }
    if (!decimalRegex.hasMatch(firstFareController.text)) {
      Fluttertoast.showToast(msg: "Invalid fare for 0-3 km");
      return true;
    }
    if (!decimalRegex.hasMatch(secondFareController.text)) {
      Fluttertoast.showToast(msg: "Invalid fare for 3-10 km");
      return true;
    }
    if (!decimalRegex.hasMatch(thirdFareController.text)) {
      Fluttertoast.showToast(msg: "Invalid fare for 10-30 km");
      return true;
    }
    if (!decimalRegex.hasMatch(fourthFareController.text)) {
      Fluttertoast.showToast(msg: "Invalid fare for above 30 km");
      return true;
    }

    return false;
  }
}
