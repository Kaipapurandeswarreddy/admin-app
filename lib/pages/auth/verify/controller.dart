import 'package:admin/pages/home/controller.dart';
import 'package:admin/pages/home/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

final otpRegEx = RegExp(r"[0-9]{6}");

class VerifyLoginController extends GetxController {
  late String mobileNumber;
  final otpController = TextEditingController();

  Future<void> handleSubmit() async {
    if (!otpRegEx.hasMatch(otpController.text)) {
      Fluttertoast.showToast(msg: "Please enter a valid OTP");
      return;
    }

    try {
      Get.context!.loaderOverlay.show();

      final response = await httpPostRequest(
        route: "/api/admin/auth/login/mobile/verify",
        body: {
          "mobile": mobileNumber,
          "otp": otpController.text,
        },
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", response["token"]);
      Get.delete<HomeController>();
      Get.offAll(() => HomePage());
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
