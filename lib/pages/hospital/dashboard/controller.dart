import 'dart:convert';

import 'package:admin/utils/utils.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

String? _hospitalDashRoleFromToken(String token) {
  try {
    final parts = token.split(".");
    if (parts.length != 3) return null;
    String body = parts[1].replaceAll('-', '+').replaceAll('_', '/');
    switch (body.length % 4) {
      case 2: body += '=='; break;
      case 3: body += '='; break;
    }
    final data = jsonDecode(utf8.decode(base64.decode(body)));
    return data["role"]?.toString();
  } catch (_) {
    return null;
  }
}

class HospitalDashboardController extends GetxController {
  final mdName = "".obs;
  final statsIncoming = 0.obs;
  final statsCompleted = 0.obs;
  final criticalCount = 0.obs;
  final recentRides = Rx<List<dynamic>>([]);
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");
    if (token == null || _hospitalDashRoleFromToken(token) != "hospital_md") {
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    try {
      final me = await httpPostRequest(route: "/api/v2/hospital/auth/me", body: {});
      mdName.value = me["name"]?.toString() ?? me["username"]?.toString() ?? "";
      final stats = await httpPostRequest(route: "/api/v2/hospital/dashboard/stats", body: {});
      statsIncoming.value = (stats["incoming"] as num?)?.toInt() ?? 0;
      statsCompleted.value = (stats["completed"] as num?)?.toInt() ?? 0;
      final rides = await httpPostRequest(route: "/api/v2/hospital/rides/incoming/list", body: {"limit": 5, "skip": 0});
      recentRides.value = List.from(rides ?? []);
      int crit = 0;
      for (var r in recentRides.value) {
        final lc = r["latest_condition"];
        if (lc != null && (lc["level"] == "critical" || lc["level"] == "worsening")) crit++;
      }
      criticalCount.value = crit;
    } catch (e) {
      safePrint(e);
    } finally {
      isLoading.value = false;
    }
  }
}
