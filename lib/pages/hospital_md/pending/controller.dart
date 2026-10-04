import 'dart:async';
import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phone-local flag binding a logged-out device to its in-review MD
/// application. Set at signup, cleared once the loop is exited
/// (approved → login, re-apply, or any successful MD login).
const pendingMDMobileKey = "pending_md_mobile";

Future<void> clearPendingMDMobile() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(pendingMDMobileKey);
  } catch (e) {
    safePrint(e);
  }
}

class HospitalMDPendingController extends GetxController {
  HospitalMDPendingController(this.mobile);

  final String mobile;
  final status = "pending".obs;
  final pendingStatus = Rxn<String>();
  final rejectionReason = Rxn<String>();
  final isLoading = false.obs;

  Timer? _pollTimer;

  @override
  void onInit() {
    super.onInit();
    fetchStatus();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) => fetchStatus(showToast: false));
  }

  @override
  void onClose() {
    _pollTimer?.cancel();
    super.onClose();
  }

  bool _hasAutoNavigated = false;

  Future<void> fetchStatus({bool showToast = true}) async {
    isLoading.value = true;
    try {
      final res = await httpPostRequest(
        route: "/api/v2/hospital/md/status",
        body: {"mobile": mobile},
      );
      final newStatus = res["status"]?.toString() ?? "pending";
      status.value = newStatus;
      pendingStatus.value = res["pending_status"]?.toString();
      rejectionReason.value = res["rejection_reason"]?.toString();
      if (newStatus == "active" && !_hasAutoNavigated) {
        _hasAutoNavigated = true;
        if (showToast) Fluttertoast.showToast(msg: "Hospital approved! Redirecting to login...");
        _pollTimer?.cancel();
        await clearPendingMDMobile();
        Future.delayed(const Duration(seconds: 2), () {
          if (Get.isRegistered<HospitalMDPendingController>()) {
            Get.offAll(() => LoginScreen());
          }
        });
      } else if (showToast && newStatus == "active") {
        Fluttertoast.showToast(msg: "Hospital approved! You can now login");
      }
    } on HTTPException catch (e) {
      if (showToast) Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
    } finally {
      isLoading.value = false;
    }
  }

  int get currentStep {
    final s = status.value;
    final ps = pendingStatus.value;
    if (s == "active") return 2;
    if (s == "rejected" || ps == "rejected" || s == "banned") return 1; // show rejected at admin check
    if (s == "pending") return 1;
    return 0;
  }

  bool get isRejected => status.value == "rejected" || pendingStatus.value == "rejected";
  bool get isApproved => status.value == "active";
}
