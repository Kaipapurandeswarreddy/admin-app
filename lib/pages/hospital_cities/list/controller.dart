import 'package:admin/models/hospital_city.dart';
import 'package:admin/pages/hospital_cities/edit/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class HospitalCityListController extends GetxController {
  final cities = Rx<List<HospitalCity>>([]);

  @override
  void onInit() {
    super.onInit();
    loadCities();
  }

  Future<void> loadCities() async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(
        route: "/api/v2/admin/hospital/cities/list",
        body: {},
      );
      cities.value = List.from(response ?? []).map((j) => HospitalCity.fromJSON(Map<String, dynamic>.from(j))).toList();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleSyncCity(HospitalCity city) async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(
        route: "/api/v2/admin/hospital/city/sync",
        body: {"id": city.id},
      );
      Fluttertoast.showToast(msg: "Synced ${city.name}: ${response?['changed'] ?? 0} hospitals");
      await loadCities();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleDelete(HospitalCity city) async {
    final confirmation = await requestConfirmation(
      title: "Confirm deletion",
      content: "Delete service area: ${city.name}?",
    );
    if (!confirmation) return;

    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/admin/hospital/cities/delete",
        body: {"_id": city.id},
      );
      await loadCities();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleEdit(HospitalCity city) async {
    final response = await Get.to(() => HospitalCityEditScreen(city: city));
    if (response == "updated") {
      await loadCities();
    }
  }
}
