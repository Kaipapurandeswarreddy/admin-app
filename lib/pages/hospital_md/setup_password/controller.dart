import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class HospitalMDSetupPasswordController extends GetxController {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  Future<bool> handleSetup() async {
    if (usernameController.text.trim().length < 4) {
      Fluttertoast.showToast(msg: "Username must be 4-20 characters");
      return false;
    }
    if (passwordController.text.length < 8) {
      Fluttertoast.showToast(msg: "Password must be at least 8 characters");
      return false;
    }
    if (passwordController.text != confirmController.text) {
      Fluttertoast.showToast(msg: "Passwords do not match");
      return false;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/md/setup-password",
        body: {"username": usernameController.text.trim(), "password": passwordController.text},
      );
      Fluttertoast.showToast(msg: "Password setup successful, please login");
      return true;
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
      return false;
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to setup password");
      return false;
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
