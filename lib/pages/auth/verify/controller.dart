import 'package:admin/pages/home/controller.dart';
import 'package:admin/pages/home/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_auth/smart_auth.dart';

final otpRegEx = RegExp(r"[0-9]{6}");

class VerifyLoginController extends GetxController {
  late String mobileNumber;
  final otpController = TextEditingController();

  final _smartAuth = SmartAuth.instance;

  @override
  void onInit() {
    super.onInit();
    _startSmsListener();
  }

  void _startSmsListener() async {
    final res = await _smartAuth.getSmsWithUserConsentApi();
    if (res.hasData) {
      otpController.text = res.requireData.code ?? '';
      handleSubmit();
    }
  }

  @override
  void onClose() {
    _smartAuth.removeUserConsentApiListener();
    otpController.dispose();
    super.onClose();
  }

  Future<void> handleSubmit() async {
    if (!otpRegEx.hasMatch(otpController.text)) {
      Fluttertoast.showToast(msg: "Please enter a valid OTP");
      return;
    }

    try {
      Get.context!.loaderOverlay.show();

      final response = await httpPostRequest(
        route: "/api/v2/admin/login/mobile/verify",
        body: {
          "mobile": mobileNumber,
          "otp": otpController.text,
        },
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("access_token", response["access_token"]);
      await prefs.setString("refresh_token", response["refresh_token"]);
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
