import 'package:admin/models/surcharge_settings.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class SurchargeSettingsController extends GetxController {
  final isLoading = true.obs;
  final settings = SurchargeSettings.defaults().obs;

  late final emergencyController = TextEditingController();
  late final nightController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchSettings();
  }

  Future<void> fetchSettings() async {
    try {
      isLoading.value = true;
      final res = await httpGetRequest(route: "/api/v2/admin/pricing/settings");
      if (res is Map) {
        settings.value = SurchargeSettings.fromJSON(Map<String, dynamic>.from(res));
      }
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to load surcharge settings");
    } finally {
      emergencyController.text = settings.value.emergencyPct.toString();
      nightController.text = settings.value.nightPct.toString();
      isLoading.value = false;
    }
  }

  Future<void> handleSave() async {
    final emergency = double.tryParse(emergencyController.text.trim());
    final night = double.tryParse(nightController.text.trim());
    if (emergency == null || emergency < 0 || emergency > 500) {
      Fluttertoast.showToast(msg: "Invalid SOS extra % (0-500)");
      return;
    }
    if (night == null || night < 0 || night > 500) {
      Fluttertoast.showToast(msg: "Invalid night extra % (0-500)");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/admin/pricing/settings", body: {
        "emergency_pct": emergency,
        "night_pct": night,
      });
      settings.value = SurchargeSettings(emergencyPct: emergency, nightPct: night);
      Fluttertoast.showToast(msg: "Surcharge settings saved");
      Get.back();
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
