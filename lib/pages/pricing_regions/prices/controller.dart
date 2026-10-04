import 'package:admin/models/ambulance_types.dart';
import 'package:admin/models/pricing_region.dart';
import 'package:admin/pages/pricing_regions/prices/edit_page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';

class RegionPricesController extends GetxController {
  RegionPricesController(this.region);

  final PricingRegion region;
  final types = Rx<List<AmbulanceType>>([]);

  @override
  void onInit() {
    super.onInit();
    loadTypes();
  }

  Future<void> loadTypes() async {
    try {
      Get.context!.loaderOverlay.show();
      await AmbulanceType.fetchAndStore();
      types.value = await AmbulanceType.loadFromLocal();
    } catch (e) {
      safePrint(e);
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> handleEdit(AmbulanceType t) async {
    RegionPrice initial = RegionPrice.fromAmbulance(region.id, t);
    try {
      final res = await httpGetRequest(route: "/api/v2/admin/regions/price?region_id=${region.id}&amb_type_id=${t.id}");
      if (res is Map<String, dynamic>) {
        initial = RegionPrice.fromJSON(Map<String, dynamic>.from(res));
      } else if (res is Map) {
        initial = RegionPrice.fromJSON(Map<String, dynamic>.from(res));
      }
    } catch (_) {
      // 404 = no override yet, edit global defaults.
    }
    await Get.to(() => RegionPriceEditScreen(region: region, ambType: t, initial: initial));
  }
}

class RegionPriceEditController extends GetxController {
  RegionPriceEditController(this.region, this.ambType, this.initial);

  final PricingRegion region;
  final AmbulanceType ambType;
  final RegionPrice initial;

  late final baseFareController = TextEditingController(text: initial.baseFare.toString());
  late final slab0 = TextEditingController(text: initial.pricingTier.isNotEmpty ? initial.pricingTier[0].costPerKm.toString() : "0");
  late final slab1 = TextEditingController(text: initial.pricingTier.length > 1 ? initial.pricingTier[1].costPerKm.toString() : "0");
  late final slab2 = TextEditingController(text: initial.pricingTier.length > 2 ? initial.pricingTier[2].costPerKm.toString() : "0");
  late final slab3 = TextEditingController(text: initial.pricingTier.length > 3 ? initial.pricingTier[3].costPerKm.toString() : "0");
  late final driverShareController = TextEditingController(text: initial.driverShare.toString());
  late final listingController = TextEditingController(text: initial.listingThreshold.toString());
  final helperIncluded = false.obs;
  final otpRequired = false.obs;

  @override
  void onInit() {
    super.onInit();
    helperIncluded.value = initial.helperIncluded;
    otpRequired.value = initial.otpRequired;
  }

  Future<void> handleSave() async {
    final share = double.tryParse(driverShareController.text.trim());
    if (share == null || share < 1 || share > 100) {
      Fluttertoast.showToast(msg: "Invalid driver share");
      return;
    }
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(route: "/api/v2/admin/regions/prices", body: {
        "region_id": region.id,
        "amb_type_id": ambType.id,
        "base_fare": double.tryParse(baseFareController.text.trim()) ?? 0,
        "pricing_tier": [
          {"threshold_distance": 3, "cost_per_km": double.tryParse(slab0.text.trim()) ?? 0},
          {"threshold_distance": 10, "cost_per_km": double.tryParse(slab1.text.trim()) ?? 0},
          {"threshold_distance": 30, "cost_per_km": double.tryParse(slab2.text.trim()) ?? 0},
          {"threshold_distance": 1000, "cost_per_km": double.tryParse(slab3.text.trim()) ?? 0},
        ],
        "driver_share": share,
        "listing_threshold": double.tryParse(listingController.text.trim()) ?? 10,
        "helper_included": helperIncluded.value,
        "otp_required": otpRequired.value,
      });
      Fluttertoast.showToast(msg: "Saved for ${region.name} / ${ambType.name}");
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
