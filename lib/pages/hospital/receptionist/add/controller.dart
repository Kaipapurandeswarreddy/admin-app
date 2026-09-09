import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class ReceptionistAddController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();

  final emailRegex = RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\-]+$');

  Future<void> handleCreate() async {
    if (nameController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "Name required");
      return;
    }
    final email = emailController.text.trim();
    if (!emailRegex.hasMatch(email)) {
      Fluttertoast.showToast(msg: "Valid email required");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/receptionist/create",
        body: {
          "name": nameController.text.trim(),
          "email": email,
          "mobile": mobileController.text.trim(),
        },
      );
      Fluttertoast.showToast(msg: "Invite sent to $email");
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
