import 'package:admin/models/ride.dart';
import 'package:admin/models/verified_driver.dart';
import 'package:admin/pages/driver/verified/add/page.dart';
import 'package:admin/pages/driver/verified/edit/page.dart';
import 'package:admin/pages/rides/list/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class VerifiedDriverListController extends GetxController {
  final list = Rx<List<VerifiedDriver>>([]);
  final skip = 0.obs;
  final total = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadDrivers();
    ever(skip, (_) => loadDrivers());
  }

  Future<void> loadDrivers() async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(
        route: "/api/v2/admin/drivers/list",
        body: {"skip": skip.value},
      );
      list.value = List.from(response["data"]).map((j) => VerifiedDriver.fromJSON(j)).toList();
      total.value = response["total"];
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleAdd() async {
    await Get.to(() => VerifiedDriverAddScreen());
    await loadDrivers();
  }

  Future<void> handleEdit(VerifiedDriver data) async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(
        route: "/api/v2/admin/drivers/details",
        body: {
          "id": data.id,
        },
      );
      data.details = DriverDetails.fromJSON(response["details"] ?? {});
      Get.context!.loaderOverlay.hide();
      await Get.to(() => VerifiedDriverEditScreen(driver: data));
      await loadDrivers();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleDelete(VerifiedDriver data) async {
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/admin/drivers/delete",
        body: {
          "id": data.id,
        },
      );
      await loadDrivers();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> showRideHistory(VerifiedDriver driver) async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(route: "/api/v2/admin/drivers/rides/list", body: {"id": driver.id});
      final rides = List.from(response).map((j) => Ride.fromJSON(j)).toList();
      Get.to(() => RidesListScreen(title: "Driver: ${driver.name}", rides: rides));
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context?.loaderOverlay.hide();
    }
  }
}
