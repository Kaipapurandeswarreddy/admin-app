import 'package:admin/models/ambulance_types.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

final nameRegEx = RegExp(r"\b([-,a-zA-ZÀ-ÿ. ']+ *)+");
final mobileRegEx = RegExp(r"[0-9]{10}");
final vehicleRegex = RegExp(r"^[A-Z]{2}[ -][0-9]{1,2}(?: [A-Z])?(?: [A-Z]*)? [0-9]{4}$");

class VerifiedDriverEditController extends GetxController {
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final vehicleController = TextEditingController();
  final dlController = TextEditingController();
  final rcController = TextEditingController();

  final atypes = Rx<List<AmbulanceType>>([]);
  String? vehicleType;

  String? photo;
  String? poiImage;
  String? dlImage;
  String? rcImage;
  String? ambFront;
  String? ambInside;

  @override
  void onInit() {
    super.onInit();
    AmbulanceType.loadFromLocal().then((a) => atypes.value = a);
  }

  Future<void> handleSubmit(String id) async {
    if (checkInvalidInputs()) return;

    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/admin/drivers/update",
        body: {
          "_id": id,
          "name": nameController.text,
          "mobile": mobileController.text,
          "photo": photo!,
          "vehicle_type": vehicleType!,
          "vehicle_registration": vehicleController.text,
          "details": {
            "poi_image": poiImage!,
            "rc_number": rcController.text,
            "rc_image": rcImage!,
            "dl_number": dlController.text,
            "dl_image": dlImage!,
            "amb_front": ambFront ?? "",
            "amb_inside": ambInside ?? "",
          },
        },
      );
      Get.back();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  bool checkInvalidInputs() {
    if (!nameRegEx.hasMatch(nameController.text)) {
      Fluttertoast.showToast(msg: "Enter a valid name!!");
      return true;
    }
    if (!mobileRegEx.hasMatch(mobileController.text)) {
      Fluttertoast.showToast(msg: "Enter a valid mobile number!!");
      return true;
    }
    if (photo == null) {
      Fluttertoast.showToast(msg: "Select an image for photo!!");
      return true;
    }
    if (vehicleType == null) {
      Fluttertoast.showToast(msg: "Select a vehicle type!!");
      return true;
    }
    if (!vehicleRegex.hasMatch(vehicleController.text)) {
      Fluttertoast.showToast(msg: "Enter a valid vehicle number!!");
      return true;
    }
    if (poiImage == null) {
      Fluttertoast.showToast(msg: "Select an image for POI!!");
      return true;
    }
    if (rcImage == null) {
      Fluttertoast.showToast(msg: "Select an image for RC!!");
      return true;
    }
    if (dlImage == null) {
      Fluttertoast.showToast(msg: "Select an image for DL!!");
      return true;
    }
    if (rcController.text == "") {
      Fluttertoast.showToast(msg: "Enter a valid RC number");
      return true;
    }
    if (dlController.text == "") {
      Fluttertoast.showToast(msg: "Enter a valid DL number");
      return true;
    }

    return false;
  }
}
