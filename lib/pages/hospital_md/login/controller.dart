import 'package:admin/pages/home/page.dart';
import 'package:admin/pages/hospital_md/pending/controller.dart';
import 'package:admin/pages/hospital_md/setup_password/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HospitalMDLoginController extends GetxController {
  final mobileController = TextEditingController();
  final otpController = TextEditingController();

  final isOTPSent = false.obs;

  Future<void> handleRequestOTP() async {
    if (mobileController.text.length != 10) {
      Fluttertoast.showToast(msg: "Enter valid 10-digit mobile");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/md/login/request-otp",
        body: {"mobile": mobileController.text},
      );
      isOTPSent.value = true;
      Fluttertoast.showToast(msg: "OTP sent");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to send OTP");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleVerify() async {
    if (otpController.text.length != 6) {
      Fluttertoast.showToast(msg: "Enter 6-digit OTP");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      final res = await httpPostRequest(
        route: "/api/v2/hospital/md/login/mobile/verify",
        body: {"mobile": mobileController.text, "otp": otpController.text},
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("access_token", res["access_token"]);
      await prefs.setString("refresh_token", res["refresh_token"]);
      await clearPendingMDMobile();
      Get.deleteAll(force: true);
      if (res["needsPasswordSetup"] == true) {
        Get.offAll(() => HospitalMDSetupPasswordScreen());
      } else {
        Get.offAll(() => HomePage());
      }
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Verification failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
