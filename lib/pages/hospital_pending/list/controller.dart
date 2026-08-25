import 'package:admin/models/pending_hospital.dart';
import 'package:admin/pages/hospital_pending/detail/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class PendingHospitalListController extends GetxController {
  final pending = Rx<List<PendingHospital>>([]);

  @override
  void onInit() {
    super.onInit();
    loadPending();
  }

  Future<void> loadPending() async {
    try {
      Get.context!.loaderOverlay.show();
      final res = await httpPostRequest(route: "/api/v2/admin/hospitals/pending/list", body: {});
      pending.value = List.from(res ?? []).map((e) => PendingHospital.fromJSON(Map<String, dynamic>.from(e))).toList();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to load pending hospitals");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> openDetail(PendingHospital p) async {
    final result = await Get.to(() => PendingHospitalDetailScreen(pending: p));
    if (result == "updated") {
      await loadPending();
    }
  }
}
