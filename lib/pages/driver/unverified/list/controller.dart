import 'package:admin/models/unverified_driver.dart';
import 'package:admin/pages/driver/unverified/detail/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UnvrfDriverListController extends GetxController {
  final list = Rx<List<UnverifiedDriver>>([]);

  @override
  void onInit() {
    super.onInit();
    loadData();
    httpPostRequest(route: "/api/v2/admin/drivers/unverified/counter", body: {}).then((response) async {
      final prefs = await SharedPreferences.getInstance();
      prefs.setString("unvrf_driver_counter", response);
    }).catchError((error) {});
  }

  Future<void> loadData() async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(route: "/api/v2/admin/drivers/unverified/list", body: {});
      final temp = List.from(response).map((j) => UnverifiedDriver.fromJSON(j)).toList();
      list.value = temp;
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> goToDetailsScreen(String id) async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(
        route: "/api/v2/admin/drivers/unverified/fetch",
        body: {
          "id": id,
        },
      );
      final temp = UnverifiedDriver.fromJSON(response);
      Get.context!.loaderOverlay.hide();

      await Get.to(() => UnvrfDriverDetailsScreen(driver: temp));
      await loadData();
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
