import 'package:admin/models/hospital_receptionist.dart';
import 'package:admin/models/hospital_staff_role.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class HospitalReceptionistListController extends GetxController {
  final receptionists = Rx<List<HospitalReceptionist>>([]);
  final roles = Rx<List<HospitalStaffRole>>([]);
  final isLoadingRoles = false.obs;
  final isLoadingStaff = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadReceptionists();
    loadRoles();
  }

  Future<void> loadReceptionists() async {
    try {
      isLoadingStaff.value = true;
      final res = await httpPostRequest(route: "/api/v2/hospital/receptionists/list", body: {});
      receptionists.value = List.from(res ?? []).map((e) => HospitalReceptionist.fromJSON(Map<String, dynamic>.from(e))).toList();
    } catch (e) {
      safePrint(e);
    } finally {
      isLoadingStaff.value = false;
    }
  }

  Future<void> loadRoles() async {
    try {
      isLoadingRoles.value = true;
      final res = await httpPostRequest(route: "/api/v2/hospital/roles/list", body: {});
      roles.value = List.from(res ?? []).map((e) => HospitalStaffRole.fromJSON(Map<String, dynamic>.from(e))).toList();
    } catch (e) {
      safePrint(e);
    } finally {
      isLoadingRoles.value = false;
    }
  }

  Future<void> handleDelete(HospitalReceptionist r) async {
    final confirm = await requestConfirmation(title: "Delete staff member?", content: "Delete ${r.name} (${r.username})?");
    if (!confirm) return;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/hospital/receptionist/delete", body: {"id": r.id});
      await loadReceptionists();
      Fluttertoast.showToast(msg: "Staff member deleted");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Delete failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleResendInvite(HospitalReceptionist r) async {
    final confirm = await requestConfirmation(title: "Resend invite?", content: "Resend credentials to ${r.email ?? r.username}?");
    if (!confirm) return;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/hospital/receptionist/resend-invite", body: {"id": r.id});
      await loadReceptionists();
      Fluttertoast.showToast(msg: "Invite resent");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Resend failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<bool> handleCreateRole(String name, String? description) async {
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
      await loadRoles();
      Fluttertoast.showToast(msg: "Role '$name' created");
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

  Future<void> handleDeleteRole(HospitalStaffRole role) async {
    final confirm = await requestConfirmation(
      title: "Delete role?",
      content: "Are you sure you want to delete role '${role.name}'? Existing staff with this role will keep their role title.",
    );
    if (!confirm) return;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/hospital/roles/delete", body: {"id": role.id});
      await loadRoles();
      Fluttertoast.showToast(msg: "Role deleted");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to delete role");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
