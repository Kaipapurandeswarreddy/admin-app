import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:admin/utils/utils.dart';
import 'package:loader_overlay/loader_overlay.dart';

class ConfigModel {
  String type;
  double referrerAmount;
  double newUserAmount;
  int ridesRequired;
  bool enabled;

  ConfigModel({
    required this.type,
    required this.referrerAmount,
    required this.newUserAmount,
    required this.ridesRequired,
    required this.enabled,
  });

  factory ConfigModel.fromJson(Map<String, dynamic> json) => ConfigModel(
        type: json["type"],
        referrerAmount: (json["referrer_amount"] ?? 0).toDouble(),
        newUserAmount: (json["new_user_amount"] ?? 0).toDouble(),
        ridesRequired: json["rides_required"] ?? 0,
        enabled: json["enabled"] ?? false,
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "referrer_amount": referrerAmount,
        "new_user_amount": newUserAmount,
        "rides_required": ridesRequired,
        "enabled": enabled,
      };
}

class ReferralConfigController extends GetxController {
  final isLoading = true.obs;
  final configs = <ConfigModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchConfig();
  }

  Future<void> fetchConfig() async {
    try {
      isLoading.value = true;
      final response = await httpGetRequest(route: "/api/v2/admin/referral/config");
      final data = response as List;
      configs.value = data.map((e) => ConfigModel.fromJson(e)).toList();

      // Ensure all 4 types exist
      final types = ["user_to_user", "user_to_driver", "driver_to_user", "driver_to_driver"];
      for (var t in types) {
        if (!configs.any((c) => c.type == t)) {
          configs.add(ConfigModel(type: t, referrerAmount: 0, newUserAmount: 0, ridesRequired: 0, enabled: false));
        }
      }
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to load config");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveConfig() async {
    try {
      Get.context!.loaderOverlay.show();
      await httpPostRequest(
        route: "/api/v2/admin/referral/config",
        body: configs.map((e) => e.toJson()).toList(),
      );
      Fluttertoast.showToast(msg: "Config saved successfully");
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Failed to save config");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}
