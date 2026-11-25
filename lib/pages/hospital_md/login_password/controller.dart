import 'package:admin/pages/home/page.dart';
import 'package:admin/pages/hospital_md/pending/controller.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HospitalMDPasswordLoginController extends GetxController {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> handleLogin() async {
    if (usernameController.text.trim().isEmpty || passwordController.text.isEmpty) {
      Fluttertoast.showToast(msg: "Enter username and password");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      final res = await httpPostRequest(
        route: "/api/v2/hospital/md/login/password",
        body: {"username": usernameController.text.trim(), "password": passwordController.text},
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("access_token", res["access_token"]);
      await prefs.setString("refresh_token", res["refresh_token"]);
      await clearPendingMDMobile();
      Get.deleteAll(force: true);
      Get.offAll(() => HomePage());
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Login failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
