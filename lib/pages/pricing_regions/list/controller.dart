import 'dart:convert';

import 'package:admin/models/pricing_region.dart';
import 'package:admin/pages/pricing_regions/add/page.dart';
import 'package:admin/pages/pricing_regions/prices/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PricingRegionListController extends GetxController {
  final regions = Rx<List<PricingRegion>>([]);

  @override
  void onInit() {
    super.onInit();
    loadRegions();
  }

  Future<void> loadRegions() async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpGetRequest(route: "/api/v2/admin/regions");
      final list = response is Map ? response['regions'] : response;
      regions.value = List.from(list ?? []).map((j) => PricingRegion.fromJSON(Map<String, dynamic>.from(j))).toList();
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
    await Get.to(() => PricingRegionAddScreen());
    await loadRegions();
  }

  Future<void> handlePrices(PricingRegion region) async {
    await Get.to(() => RegionPricesScreen(region: region));
    await loadRegions();
  }

  Future<void> handleRefresh(PricingRegion region) async {
    if (region.isCircle) {
      Fluttertoast.showToast(msg: "Circle region — delete + re-add to change it");
      return;
    }
    final confirmation = await requestConfirmation(
      title: "Refresh border",
      content: "Re-pull OSM border for ${region.name}? (bifurcations/merges)",
    );
    if (!confirmation) return;
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(route: "/api/v2/admin/regions/refresh", body: {"id": region.id});
      final cells = response is Map ? response['cells'] : null;
      Fluttertoast.showToast(msg: "Refreshed (${cells ?? '?'} boxes)");
      await loadRegions();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleDelete(PricingRegion region) async {
    final confirmation = await requestConfirmation(
      title: "Confirm deletion",
      content: "Delete pricing region: ${region.name}? Rides fall back to global price.",
    );
    if (!confirmation) return;
    try {
      Get.context!.loaderOverlay.show();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      final response = await http.delete(
        Uri.parse("$domain/api/v2/admin/regions/${region.id}"),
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
      await loadRegions();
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
