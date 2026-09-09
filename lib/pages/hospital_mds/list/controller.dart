import 'package:admin/models/hospital_md.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class HospitalMDListController extends GetxController {
  final mds = Rx<List<HospitalMD>>([]);

  @override
  void onInit() {
    super.onInit();
    loadMDs();
  }

  Future<void> loadMDs() async {
    try {
      Get.context!.loaderOverlay.show();
      final res = await httpPostRequest(route: "/api/v2/admin/hospital/mds/list", body: {});
      mds.value = List.from(res ?? []).map((e) => HospitalMD.fromJSON(Map<String, dynamic>.from(e))).toList();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to load MDs");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleBan(HospitalMD md) async {
    final confirm = await requestConfirmation(title: "Ban MD login?", content: "Ban ${md.name} (${md.mobile})? Hospital details will be kept, but MD will not be able to login.");
    if (!confirm) return;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/admin/hospital/mds/ban", body: {"id": md.id});
      Fluttertoast.showToast(msg: "MD banned");
      await loadMDs();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Ban failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleUnban(HospitalMD md) async {
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/admin/hospital/mds/unban", body: {"id": md.id});
      Fluttertoast.showToast(msg: "MD unbanned");
      await loadMDs();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unban failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleDelete(HospitalMD md) async {
    final confirm = await requestConfirmation(title: "Delete MD login?", content: "Delete login for ${md.name} (${md.mobile})? Hospital will be retained. This cannot be undone.");
    if (!confirm) return;
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/admin/hospital/mds/delete", body: {"id": md.id});
      Fluttertoast.showToast(msg: "MD login deleted, hospital retained");
      await loadMDs();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Delete failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
