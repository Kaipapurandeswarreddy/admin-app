import 'dart:convert';

import 'package:admin/models/ambulance_types.dart';
import 'package:admin/pages/ambulance/edit/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AmbulanceListController extends GetxController {
  final ambulanceList = Rx<List<AmbulanceType>>([]);

  @override
  void onInit() {
    super.onInit();
    loadAmbulances();
  }

  Future<void> loadAmbulances() async {
    Get.context!.loaderOverlay.show();
    await AmbulanceType.fetchAndStore();
    ambulanceList.value = await AmbulanceType.loadFromLocal();
    Get.context!.loaderOverlay.hide();
  }

  Future<void> handleDelete(AmbulanceType ambulance) async {
    final confirmation = await requestConfirmation(title: "Confirm deletion", content: "Delete ambulance type: ${ambulance.name}?");
    if (!confirmation) return;

    try {
      Get.context!.loaderOverlay.show();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final response = await http.delete(
        Uri.parse("$domain/api/v2/admin/ambulance_types/${ambulance.id}"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'X-API-Key': apiKey,
          'Authorization': token != null ? 'Bearer $token' : '',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        throw HTTPException(decoded["detail"] ?? "Failed to delete");
      }

      await AmbulanceType.fetchAndStore();
      await loadAmbulances();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleUpdate(AmbulanceType ambulance) async {
    await Get.to(() => AmbulanceEditScreen(ambulanceType: ambulance));
    await loadAmbulances();
  }
}
