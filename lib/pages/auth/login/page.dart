import 'package:admin/pages/auth/admin_login/page.dart';
import 'package:admin/pages/hospital_md/login/page.dart';
import 'package:admin/pages/hospital_md/signup/page.dart';
import 'package:admin/widgets/legalFooter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = context.theme.colorScheme.primary;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Container(
            width: 1.sw,
            height: 1.sh,
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(100.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 150.h),
                  Center(
                    child: Image.asset(
                      "assets/ambigo/logo_orange.jpg",
                      height: 500.h,
                    ),
                  ),
                  Spacer(),
                  Text(
                    "choose_continue".tr,
                    textAlign: TextAlign.center,
                    style: context.textTheme.labelMedium!.copyWith(
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 50.h),
                  ElevatedButton(
                    onPressed: () => Get.to(() => HospitalMDLoginScreen()),
                    style: context.theme.elevatedButtonTheme.style,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.local_hospital, size: 50.sp),
                        SizedBox(width: 30.w),
                        Text("Hospital MD Login".tr),
                      ],
                    ),
                  ),
                  SizedBox(height: 40.h),
                  OutlinedButton(
                    onPressed: () => Get.to(() => HospitalMDSignupScreen()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primary,
                      backgroundColor: Colors.white,
                      side: BorderSide(color: primary, width: 2),
                      padding: EdgeInsets.symmetric(vertical: 35.h, horizontal: 100.w),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
                      textStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 45.sp,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_alt_1, size: 50.sp),
                        SizedBox(width: 30.w),
                        Text("Hospital MD Signup".tr),
                      ],
                    ),
                  ),
                  SizedBox(height: 40.h),
                  Row(
                    children: [
                      Expanded(child: Divider(color: Color(0xFFE5E7EB), thickness: 1)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 30.w),
                        child: Text(
                          "or".tr,
                          style: context.textTheme.labelMedium!.copyWith(
                            color: Color(0xFF6B7280),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Color(0xFFE5E7EB), thickness: 1)),
                    ],
                  ),
                  SizedBox(height: 40.h),
                  ElevatedButton(
                    onPressed: () => Get.to(() => AdminLoginScreen()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFF3F4F6),
                      foregroundColor: Colors.black87,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 100.w),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
                      textStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 45.sp,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.gpp_good, size: 50.sp),
                        SizedBox(width: 30.w),
                        Text("admin_login".tr),
                      ],
                    ),
                  ),
                  Spacer(),
                  LegalFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
