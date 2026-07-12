import 'package:admin/pages/auth/verify/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

final mobileRegEx = RegExp(r"[0-9]{10}");

class LoginController extends GetxController {
  final mobileController = TextEditingController();

  Future<void> handleLogin() async {
    if (!mobileRegEx.hasMatch(mobileController.text)) {
      Fluttertoast.showToast(msg: "Invalid mobile number");
      return;
    }

    try {
      Get.context!.loaderOverlay.show();

      final response = await httpPostRequest(
        route: "/api/v2/admin/login/mobile",
        body: {
          "mobile": mobileController.text,
        },
      );
      Get.offAll(() => VerifyLoginScreen(mobileNumber: mobileController.text, name: response["name"] ?? ""));
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
