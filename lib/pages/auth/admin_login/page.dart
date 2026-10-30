import 'package:admin/widgets/legalFooter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../login/controller.dart';

class AdminLoginScreen extends StatelessWidget {
  AdminLoginScreen({super.key});

  final controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    final primary = context.theme.colorScheme.primary;
    final ink = Color(0xFF111827);
    final muted = Color(0xFF6B7280);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            width: 1.sw,
            height: 1.sh,
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 70.w, vertical: 50.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: () => Get.back(),
                    customBorder: CircleBorder(),
                    child: Container(
                      width: 110.r,
                      height: 110.r,
                      decoration: BoxDecoration(color: Color(0xFFF3F4F6), shape: BoxShape.circle),
                      child: Icon(Icons.chevron_left, size: 70.sp, color: ink),
                    ),
                  ),
                ),
                SizedBox(height: 60.h),
                Center(
                  child: Image.asset(
                    "assets/ambigo/logo_orange.jpg",
                    height: 300.h,
                  ),
                ),
                SizedBox(height: 50.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 14.h),
                    decoration: BoxDecoration(
                      color: Color(0xFFFDEDE4),
                      borderRadius: BorderRadius.circular(60.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.gpp_good, size: 34.sp, color: primary),
                        SizedBox(width: 12.w),
                        Text(
                          "admin_access".tr,
                          style: TextStyle(fontSize: 34.sp, fontWeight: FontWeight.w600, color: primary),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                Text(
                  "admin_login".tr,
                  style: TextStyle(fontSize: 70.sp, fontWeight: FontWeight.w700, color: ink),
                ),
                SizedBox(height: 18.h),
                Text(
                  "admin_login_subtitle".tr,
                  style: TextStyle(fontSize: 38.sp, height: 1.45, color: muted),
                ),
                SizedBox(height: 45.h),
                Text(
                  "mobile_number".tr,
                  style: TextStyle(fontSize: 36.sp, fontWeight: FontWeight.w600, color: ink),
                ),
                SizedBox(height: 16.h),
                Container(
                  height: 150.h,
                  padding: EdgeInsets.symmetric(horizontal: 32.w),
                  decoration: BoxDecoration(
                    color: Color(0xFFFAFAFA),
                    border: Border.all(color: Color(0xFFE5E7EB)),
                    borderRadius: BorderRadius.circular(28.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.smartphone, size: 48.sp, color: Color(0xFF374151)),
                      SizedBox(width: 20.w),
                      Text("+91", style: TextStyle(fontSize: 42.sp, fontWeight: FontWeight.w600, color: ink)),
                      SizedBox(width: 20.w),
                      Container(width: 2, height: 60.h, color: Color(0xFFE5E7EB)),
                      SizedBox(width: 28.w),
                      Expanded(
                        child: TextField(
                          controller: controller.mobileController,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(fontSize: 42.sp, color: ink),
                          decoration: InputDecoration.collapsed(
                            hintText: "enter_mobile_number".tr,
                            hintStyle: TextStyle(fontSize: 40.sp, color: Color(0xFF9CA3AF)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 35.h),
                ElevatedButton(
                  onPressed: controller.handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(vertical: 38.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40.r)),
                    textStyle: TextStyle(fontSize: 46.sp, fontWeight: FontWeight.bold),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("get_otp".tr),
                      SizedBox(width: 20.w),
                      Icon(Icons.mail_outline, size: 52.sp),
                    ],
                  ),
                ),
                SizedBox(height: 28.h),
                Center(
                  child: InkWell(
                    onTap: () => Get.back(),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: "not_admin".tr,
                            style: TextStyle(fontSize: 34.sp, color: muted),
                          ),
                          TextSpan(text: " ", style: TextStyle(fontSize: 34.sp)),
                          TextSpan(
                            text: "back_to_md".tr,
                            style: TextStyle(fontSize: 34.sp, fontWeight: FontWeight.w700, color: primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Spacer(),
                LegalFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
