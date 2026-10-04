import 'package:admin/models/md_ambulance.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class MDAmbulanceListController extends GetxController {
  final ambulances = Rx<List<MDAmbulance>>([]);
  final expanded = Rx<Set<String>>({});
  final labelController = TextEditingController();
  final mobileControllers = <String, TextEditingController>{};

  final mobileRegex = RegExp(r'^[6-9]\d{9}$');

  @override
  void onInit() {
    super.onInit();
    loadAmbulances();
  }

  @override
  void onClose() {
    labelController.dispose();
    for (final c in mobileControllers.values) {
      c.dispose();
    }
    super.onClose();
  }

  TextEditingController mobileControllerFor(String ambulanceId) {
    return mobileControllers.putIfAbsent(ambulanceId, () => TextEditingController());
  }

  Future<void> loadAmbulances() async {
    try {
      final res = await httpPostRequest(route: "/api/v2/hospital/ambulances/list", body: {});
      ambulances.value = List.from(res ?? []).map((e) => MDAmbulance.fromJSON(Map<String, dynamic>.from(e))).toList();
    } catch (e) {
      safePrint(e);
    }
  }

  void toggleExpanded(String id) {
    final next = Set<String>.from(expanded.value);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    expanded.value = next;
  }

  Future<void> handleCreateAmbulance() async {
    final label = labelController.text.trim();
    if (label.isEmpty) {
      Fluttertoast.showToast(msg: "Enter ambulance label (e.g. Ambulance-1)");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/hospital/ambulances/create", body: {"label": label});
      labelController.clear();
      Get.back();
      await loadAmbulances();
      Fluttertoast.showToast(msg: "Ambulance added");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to create ambulance");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleAddNumber(MDAmbulance ambulance) async {
    final mobile = mobileControllerFor(ambulance.id).text.trim();
    if (!mobileRegex.hasMatch(mobile)) {
      Fluttertoast.showToast(msg: "Enter valid 10-digit mobile number");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/ambulances/numbers/add",
        body: {"ambulance_id": ambulance.id, "mobile": mobile},
      );
      mobileControllerFor(ambulance.id).clear();
      await loadAmbulances();
      Fluttertoast.showToast(msg: "Number added (inactive — activate to allow login)");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to add number");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleToggleNumber(MDAmbulance ambulance, MDAmbulanceDriver driver, bool active) async {
    final action = active ? "Activate" : "Deactivate";
    if (active) {
      final confirm = await requestConfirmation(
        title: "$action number?",
        content: "Activating ${driver.mobile} will deactivate the current active number under ${ambulance.label} and any other active link for this number.",
      );
      if (!confirm) return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/hospital/ambulances/numbers/active",
        body: {"ambulance_id": ambulance.id, "mobile": driver.mobile, "active": active},
      );
      await loadAmbulances();
      Fluttertoast.showToast(msg: active ? "Activated — driver can login" : "Deactivated — driver login blocked");
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Update failed");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
