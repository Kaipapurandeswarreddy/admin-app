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
      await httpPostRequest(
        route: "/api/v2/admin/hospital/city/sync",
        body: {"id": city.id},
      );
      Get.context!.loaderOverlay.hide();
      Fluttertoast.showToast(msg: "Sync started for ${city.name} — polling for completion");
      await _pollSyncStatus(city);
    } on HTTPException catch (e) {
      Get.context!.loaderOverlay.hide();
      // 409 means a sync is already running — just poll for its result.
      if (e.detail.toLowerCase().contains("already running")) {
        Fluttertoast.showToast(msg: "Sync already running — polling for completion");
        await _pollSyncStatus(city);
        return;
      }
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      Get.context!.loaderOverlay.hide();
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    }
  }

  // Seeding takes minutes (Google pagination + per-row writes), far beyond
  // the 15s HTTP timeout — the server runs it in the background, so poll the
  // status endpoint instead of waiting on one request.
  Future<void> _pollSyncStatus(HospitalCity city) async {
    const maxPolls = 200; // 200 x 3s ~= 10 min (server job cap)
    for (var i = 0; i < maxPolls; i++) {
      await Future.delayed(const Duration(seconds: 3));
      try {
        final res = await httpPostRequest(
          route: "/api/v2/admin/hospital/city/sync/status",
          body: {},
        );
        final running = res?['running'] == true;
        if (!running) {
          final err = res?['error']?.toString() ?? "";
          if (err.isNotEmpty) {
            Fluttertoast.showToast(msg: "Sync failed: $err");
          } else {
            Fluttertoast.showToast(msg: "Synced ${city.name}: ${res?['changed'] ?? 0} hospitals");
          }
          await loadCities();
          return;
        }
      } on HTTPException catch (e) {
        safePrint(e);
      } catch (e) {
        safePrint(e);
      }
    }
    Fluttertoast.showToast(msg: "Sync still running — check Last synced later");
    await loadCities();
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
