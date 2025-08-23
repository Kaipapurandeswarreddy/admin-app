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

  @override
  void onInit() {
    super.onInit();
    loadDrivers();
  }

  Future<void> loadDrivers() async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(route: "/api/admin/driver/list", body: {});
      list.value = List.from(response).map((j) => VerifiedDriver.fromJSON(j)).toList();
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
        route: "/api/admin/driver/details",
        body: {
          "id": data.id,
        },
      );
      data.details = DriverDetails.fromJSON(response);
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
        route: "/api/admin/driver/delete",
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
      final response = await httpPostRequest(route: "/api/admin/rides/driver/list", body: {"id": driver.id});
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
