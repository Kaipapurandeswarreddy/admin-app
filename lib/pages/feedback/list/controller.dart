import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class FeedbackAdminController extends GetxController {
  final driverRatings = Rx<List<Map<String, dynamic>>>([]);
  final generalFeedback = Rx<List<Map<String, dynamic>>>([]);
  final loading = false.obs;

  Future<void> loadFeedback() async {
    loading.value = true;
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(route: "/api/v2/admin/feedback/list", body: {});
      final all = List<Map<String, dynamic>>.from(response);

      driverRatings.value = all.where((f) =>
        f["driver_id"] != null && f["driver_id"].toString().isNotEmpty &&
        f["ride_id"] != null && f["ride_id"].toString().isNotEmpty
      ).toList();

      generalFeedback.value = all.where((f) =>
        f["driver_id"] == null || f["driver_id"].toString().isEmpty ||
        f["ride_id"] == null || f["ride_id"].toString().isEmpty
      ).toList();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
      loading.value = false;
    }
  }
}
