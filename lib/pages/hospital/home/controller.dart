import 'package:admin/models/hospital_receptionist.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class HospitalHomeController extends GetxController {
  final hospitalName = "".obs;
  final mdName = "".obs;
  final email = "".obs;
  final mobile = "".obs;
  final receptionists = Rx<List<HospitalReceptionist>>([]);

  @override
  void onInit() {
    super.onInit();
    loadProfile();
    loadReceptionists();
  }

  Future<void> loadProfile() async {
    try {
      final res = await httpPostRequest(route: "/api/v2/hospital/auth/me", body: {});
      mdName.value = res["name"] ?? "";
      email.value = res["email"] ?? "";
      mobile.value = res["mobile"] ?? "";
      hospitalName.value = res["hospital_id"] ?? "";
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
    }
  }

  Future<void> loadReceptionists() async {
    try {
      final res = await httpPostRequest(route: "/api/v2/hospital/receptionists/list", body: {});
      receptionists.value = List.from(res ?? []).map((e) => HospitalReceptionist.fromJSON(Map<String, dynamic>.from(e))).toList();
    } catch (e) {
      safePrint(e);
    }
  }

  Future<void> handleDeleteReceptionist(HospitalReceptionist r) async {
    final confirm = await requestConfirmation(title: "Delete receptionist?", content: "Delete ${r.username}?");
    if (!confirm) return;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/hospital/receptionist/delete", body: {"id": r.id});
      await loadReceptionists();
      Fluttertoast.showToast(msg: "Deleted");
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
}
