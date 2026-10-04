import 'dart:async';

import 'package:admin/models/pricing_region.dart';
import 'package:admin/pages/pricing_regions/prices/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

// Local search over seeded regions (offline data, instant, never rate-limited).
// Tap a result to open its prices. Villages without a border use the circle form.
class PricingRegionAddController extends GetxController {
  final searchController = TextEditingController();
  final nameController = TextEditingController();
  final latController = TextEditingController();
  final lngController = TextEditingController();
  final radiusController = TextEditingController(text: "30");

  final places = Rx<List<PricingRegion>>([]);
  final searching = false.obs;
  Timer? _debounce;

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void onSearchChanged(String text) {
    _debounce?.cancel();
    if (text.trim().length < 2) {
      places.value = [];
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!searching.value) searchPlaces(text.trim());
    });
  }

  Future<void> searchPlaces(String query) async {
    try {
      searching.value = true;
      final response = await httpPostRequest(route: "/api/v2/admin/regions/search", body: {"query": query});
      final list = response is Map ? response['places'] : response;
      places.value = List.from(list ?? []).map((j) => PricingRegion.fromJSON(Map<String, dynamic>.from(j))).toList();
      if (places.value.isEmpty) {
        Fluttertoast.showToast(msg: "Not a seeded region — use circle below for villages");
      }
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
    } finally {
      searching.value = false;
    }
  }

  Future<void> openPrices(PricingRegion region) async {
    await Get.to(() => RegionPricesScreen(region: region));
  }

  Future<void> handleCircleFallback() async {
    final lat = double.tryParse(latController.text.trim());
    final lng = double.tryParse(lngController.text.trim());
    final radiusKm = double.tryParse(radiusController.text.trim()) ?? 30;
    if (lat == null || lng == null || (lat == 0 && lng == 0)) {
      Fluttertoast.showToast(msg: "Enter valid lat + lng for circle fallback");
      return;
    }
    final name = nameController.text.trim().isEmpty ? "Region $lat,$lng" : nameController.text.trim();
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/admin/regions/fetch",
        body: {"name": name, "lat": lat, "lng": lng, "radius_m": radiusKm * 1000},
        successCode: 201,
      );
      Fluttertoast.showToast(msg: "Circle region saved");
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
