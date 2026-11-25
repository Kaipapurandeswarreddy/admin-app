import 'package:admin/models/hospital_staff_role.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class ReceptionistAddController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();

  final roles = Rx<List<HospitalStaffRole>>([]);
  final selectedRole = Rxn<HospitalStaffRole>();
  final isLoadingRoles = false.obs;

  final emailRegex = RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\-]+$');

  @override
  void onInit() {
    super.onInit();
    loadRoles();
  }

  Future<void> loadRoles({String? autoSelectName}) async {
    try {
      isLoadingRoles.value = true;
      final res = await httpPostRequest(route: "/api/v2/hospital/roles/list", body: {});
      final list = List.from(res ?? []).map((e) => HospitalStaffRole.fromJSON(Map<String, dynamic>.from(e))).toList();
      roles.value = list;
      if (list.isNotEmpty) {
        if (autoSelectName != null) {
          final found = list.firstWhereOrNull((r) => r.name.toLowerCase() == autoSelectName.toLowerCase());
          selectedRole.value = found ?? list.first;
        } else if (selectedRole.value == null) {
          selectedRole.value = list.first;
        } else {
          // retain selection if still exists
          final found = list.firstWhereOrNull((r) => r.id == selectedRole.value!.id);
          selectedRole.value = found ?? list.first;
        }
      } else {
        selectedRole.value = null;
      }
    } catch (e) {
      safePrint(e);
    } finally {
      isLoadingRoles.value = false;
    }
  }

  Future<bool> handleQuickCreateRole(String name, String? description) async {
    if (name.trim().isEmpty) {
      Fluttertoast.showToast(msg: "Role name is required");
      return false;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/roles/create",
        body: {
          "name": name.trim(),
          if (description != null && description.trim().isNotEmpty) "description": description.trim(),
        },
      );
      await loadRoles(autoSelectName: name.trim());
      Fluttertoast.showToast(msg: "Role '$name' created and selected");
      return true;
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
      return false;
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to create role");
      return false;
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleCreate() async {
    if (nameController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "Name required");
      return;
    }
    if (selectedRole.value == null) {
      Fluttertoast.showToast(msg: "Please select or create a staff role first");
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
          "role": selectedRole.value!.name,
          "role_id": selectedRole.value!.id,
        },
      );
      Fluttertoast.showToast(msg: "Invite sent to $email");
      Get.back(result: "created");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to create staff member");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
