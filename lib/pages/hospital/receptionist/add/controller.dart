import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class ReceptionistAddController extends GetxController {
  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final mobileController = TextEditingController();

  Future<void> handleCreate() async {
    if (nameController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "Name required");
      return;
    }
    if (usernameController.text.trim().length < 4) {
      Fluttertoast.showToast(msg: "Username 4-20 chars");
      return;
    }
    if (passwordController.text.length < 8) {
      Fluttertoast.showToast(msg: "Password >=8 chars");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/receptionist/create",
        body: {
          "name": nameController.text.trim(),
          "username": usernameController.text.trim(),
          "password": passwordController.text,
          "mobile": mobileController.text.trim(),
        },
      );
      Fluttertoast.showToast(msg: "Receptionist created");
      Get.back(result: "created");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to create");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
