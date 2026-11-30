import 'package:admin/models/ambulance_types.dart';
import 'package:admin/models/unverified_driver.dart';
import 'package:admin/utils/utils.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';

final vehicleRegex = RegExp(r"^[A-Z]{2}[ -][0-9]{1,2}(?: [A-Z])?(?: [A-Z]*)? [0-9]{4}$");

class UnvrfDriverDetailsController extends GetxController {
  final dlController = TextEditingController();
  final rcController = TextEditingController();
  final vehicleController = TextEditingController();

  final atypes = Rx<List<AmbulanceType>>([]);
  String? selectedType;

  @override
  void onInit() {
    super.onInit();
    _loadAmbulanceTypes();
  }

  Future<void> _loadAmbulanceTypes() async {
    var list = await AmbulanceType.loadFromLocal();
    if (list.isEmpty) {
      await AmbulanceType.fetchAndStore();
      list = await AmbulanceType.loadFromLocal();
    }
    atypes.value = list;
  }

  Future<void> handleVerify(UnverifiedDriver data) async {
    if (checkInvalidInputs()) return;

    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/admin/drivers/unverified/accept",
        body: {
          "_id": data.id,
          "name": data.name,
          "mobile": data.mobile,
          "photo": data.portraitImage,
          "vehicle_type": selectedType!,
          "vehicle_registration": vehicleController.text,
          "details": {
            "poi_image": data.poiImage,
            "rc_number": rcController.text,
            "rc_image": data.rcImage,
            "dl_number": dlController.text,
            "dl_image": data.dlImage,
            "amb_front": data.ambFront,
            "amb_inside": data.ambInside,
          },
          "location": data.location?.toJSON(),
          "fcm_token": data.fcmToken,
          "jwt_token": data.jwtToken,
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

  Future<void> handleReject(String id) async {
    final reason = await getReason();

    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/admin/drivers/unverified/reject",
        body: {
          "driver_id": id,
          "error_message": reason,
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
    if (dlController.text == "") {
      Fluttertoast.showToast(msg: "Enter valid DL number");
      return true;
    }
    if (rcController.text == "") {
      Fluttertoast.showToast(msg: "Enter valid RC number");
      return true;
    }
    if (!vehicleRegex.hasMatch(vehicleController.text)) {
      Fluttertoast.showToast(msg: "Enter a valid Vehicle number");
      return true;
    }
    if (selectedType == null) {
      Fluttertoast.showToast(msg: "Select an ambulance type");
      return true;
    }

    return false;
  }
}

Future<String> getReason() async {
  final controller = TextEditingController();

  await showDialog(
    context: Get.context!,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      content: SizedBox(
        height: 180,
        child: CustomInputField(controller: controller, title: "Enter the reason", placeholder: "-Enter-".tr, textInputType: TextInputType.text, maxLines: 4),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: Get.context!.theme.colorScheme.primary,
            foregroundColor: Color(0xffffffff),
            textStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            padding: EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => Navigator.pop(ctx),
          child: Text('submit'.tr),
        ),
      ],
    ),
  );

  return controller.text;
}
