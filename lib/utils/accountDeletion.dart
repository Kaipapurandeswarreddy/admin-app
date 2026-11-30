import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/utils/authToken.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared permanent account deletion flow for `hospital_md` and `admin`/`super_admin`.
Future<void> startAdminAccountDeletionFlow(BuildContext context) async {
  bool loadingClosed = false;
  Get.dialog(
    const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
    barrierDismissible: false,
  );

  void dismissLoading() {
    if (!loadingClosed && (Get.isDialogOpen ?? false)) {
      loadingClosed = true;
      Get.back();
    }
  }

  Map<String, dynamic> preflight;
  try {
    final resp = await httpPostRequest(
      route: "/api/v2/auth/delete-account/preflight",
      body: {},
    );
    preflight = resp is Map<String, dynamic>
        ? resp
        : Map<String, dynamic>.from(resp as Map);
  } on HTTPException catch (e) {
    dismissLoading();
    Fluttertoast.showToast(msg: e.detail);
    return;
  } catch (_) {
    dismissLoading();
    Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!".tr);
    return;
  }

  dismissLoading();

  if (preflight["can_delete"] != true) {
    final reason = preflight["reason"]?.toString() ??
        "Your account cannot be deleted right now.";
    await Get.dialog(
      AlertDialog(
        title: Text("Cannot Delete Account".tr),
        content: Text(reason),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text("okay".tr)),
        ],
      ),
    );
    return;
  }

  final requiresPassword = preflight["requires_password"] == true;
  final isSoleMD = preflight["is_sole_md"] == true;
  final hospitalName = preflight["hospital_name"]?.toString() ?? "your hospital";
  final staffCount = (preflight["staff_count"] is num)
      ? (preflight["staff_count"] as num).toInt()
      : 0;
  final needsHospitalClosureAck = isSoleMD && staffCount > 0;

  final confirmCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  bool confirmHospitalClosure = false;
  bool submitting = false;
  String? inlineError;

  await Get.dialog(
    StatefulBuilder(
      builder: (ctx, setState) {
        final hasDeleteWord = confirmCtrl.text.trim().toUpperCase() == "DELETE";
        final hasPassword =
            !requiresPassword || passwordCtrl.text.trim().isNotEmpty;
        final hasClosureAck =
            !needsHospitalClosureAck || confirmHospitalClosure;
        final canConfirm =
            hasDeleteWord && hasPassword && hasClosureAck && !submitting;

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
          title: Text(
            "Delete Account?".tr,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w800,
              color: const Color(0xFFDC2626),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "This action is permanent and cannot be undone. Your account credentials, profile, and active sessions will be permanently deleted."
                      .tr,
                  style: GoogleFonts.inter(
                    fontSize: 28.sp,
                    color: Colors.black87,
                    height: 1.45,
                  ),
                ),
                if (isSoleMD) ...[
                  SizedBox(height: 18.h),
                  Container(
                    padding: EdgeInsets.all(18.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          staffCount > 0
                              ? "Warning: You are the only Managing Director for $hospitalName. Deleting your account will also close the hospital listing and remove $staffCount staff portal account(s)."
                              : "Warning: You are the only Managing Director for $hospitalName. Deleting your account will also close the hospital listing on Ambigo.",
                          style: GoogleFonts.inter(
                            fontSize: 25.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF991B1B),
                          ),
                        ),
                        if (needsHospitalClosureAck) ...[
                          SizedBox(height: 10.h),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            value: confirmHospitalClosure,
                            activeColor: const Color(0xFFDC2626),
                            onChanged: submitting
                                ? null
                                : (val) => setState(() {
                                      confirmHospitalClosure = val == true;
                                      inlineError = null;
                                    }),
                            title: Text(
                              "I confirm closing $hospitalName and removing $staffCount staff account(s)",
                              style: GoogleFonts.inter(
                                fontSize: 24.sp,
                                color: const Color(0xFF7F1D1D),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (requiresPassword) ...[
                  SizedBox(height: 20.h),
                  Text(
                    "Current Password".tr,
                    style: GoogleFonts.inter(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  TextField(
                    controller: passwordCtrl,
                    enabled: !submitting,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: "Enter password".tr,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    onChanged: (_) => setState(() {
                      inlineError = null;
                    }),
                  ),
                ],
                SizedBox(height: 20.h),
                Text(
                  "Type DELETE to confirm".tr,
                  style: GoogleFonts.inter(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 10.h),
                TextField(
                  controller: confirmCtrl,
                  enabled: !submitting,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: "DELETE",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  onChanged: (_) => setState(() {
                    inlineError = null;
                  }),
                ),
                if (inlineError != null) ...[
                  SizedBox(height: 12.h),
                  Text(
                    inlineError!,
                    style: GoogleFonts.inter(
                      fontSize: 24.sp,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Get.back(),
              child: Text("cancel".tr),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: !canConfirm
                  ? null
                  : () async {
                      setState(() {
                        submitting = true;
                        inlineError = null;
                      });
                      try {
                        await httpPostRequest(
                          route: "/api/v2/auth/delete-account",
                          body: {
                            "confirmation": confirmCtrl.text.trim(),
                            if (requiresPassword)
                              "password": passwordCtrl.text,
                            if (isSoleMD)
                              "confirm_hospital_closure":
                                  needsHospitalClosureAck
                                      ? confirmHospitalClosure
                                      : true,
                          },
                        );
                        if (Get.isDialogOpen ?? false) Get.back();
                        await _teardownAfterAdminDeletion();
                      } on HTTPException catch (e) {
                        setState(() {
                          submitting = false;
                          inlineError = e.detail;
                        });
                      } catch (_) {
                        setState(() {
                          submitting = false;
                          inlineError =
                              "Unexpected error occurred, please try again!".tr;
                        });
                      }
                    },
              child: submitting
                  ? SizedBox(
                      width: 28.w,
                      height: 28.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text("Delete Forever".tr),
            ),
          ],
        );
      },
    ),
    barrierDismissible: false,
  );
  confirmCtrl.dispose();
  passwordCtrl.dispose();
}

Future<void> _teardownAfterAdminDeletion() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove("access_token");
  await prefs.remove("refresh_token");
  resetAuthTokenCache();
  Get.deleteAll(force: true);
  Fluttertoast.showToast(msg: "Your account has been permanently deleted.".tr);
  Get.offAll(() => LoginScreen());
}
