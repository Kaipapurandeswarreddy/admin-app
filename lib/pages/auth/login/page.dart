import 'package:admin/pages/hospital_md/login/page.dart';
import 'package:admin/pages/hospital_md/signup/page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import 'controller.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Container(
            width: 1.sw,
            height: 1.sh,
            color: Colors.white,
            child: Stack(
              children: [
                // CustomPaint(
                //   size: MediaQuery.of(context).size,
                //   painter: BackgroundPaint(),
                // ),
                Padding(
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
                      SizedBox(height: 200.h),
                      TextField(
                        controller: controller.mobileController,
                        keyboardType: TextInputType.phone,
                        style: context.textTheme.titleMedium,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            gapPadding: 0,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          filled: true,
                          fillColor: Color(0x6BE7E7E7),
                          prefixIcon: Icon(Icons.phone_iphone),
                          prefixIconConstraints: BoxConstraints(
                            minWidth: 200.w,
                          ),
                          prefixIconColor: Colors.black54,
                          labelText: "Enter Mobile Number",
                          labelStyle: context.textTheme.labelMedium,
                        ),
                      ),
                      SizedBox(height: 200.h),
                      ElevatedButton(
                        onPressed: controller.handleLogin,
                        style: context.theme.elevatedButtonTheme.style,
                        child: Row(
                          children: [
                            Spacer(),
                            Text("get_otp".tr),
                            SizedBox(width: 40.w),
                            Icon(Icons.mail),
                            Spacer(),
                          ],
                        ),
                      ),
                      SizedBox(height: 60.h),
                      OutlinedButton(
                        onPressed: () => Get.to(() => HospitalMDLoginScreen()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: context.theme.colorScheme.primary,
                          side: BorderSide(color: context.theme.colorScheme.primary),
                          padding: EdgeInsets.symmetric(vertical: 35.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.local_hospital, size: 45.sp),
                            SizedBox(width: 20.w),
                            Text("Hospital MD Login".tr, style: context.textTheme.titleMedium),
                          ],
                        ),
                      ),
                      SizedBox(height: 30.h),
                      TextButton(
                        onPressed: () => Get.to(() => HospitalMDSignupScreen()),
                        child: Text("Hospital MD Signup".tr, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.primary)),
                      ),
                      Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () async {
                              await launchUrl(Uri.parse("https://ambigo.in/privacy-policy"));
                            },
                            child: Text("privacy_policy".tr, style: context.textTheme.labelMedium),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Text("empty_key".tr, style: context.textTheme.labelMedium),
                          ),
                          TextButton(
                            onPressed: () async {
                              await launchUrl(Uri.parse("https://ambigo.in/terms-conditions"));
                            },
                            child: Text("terms_conditions".tr, style: context.textTheme.labelMedium),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BackgroundPaint extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Use the canvas to draw something
    var paint = Paint();
    paint.color = Color(0xA9FF520D);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: (size.width * 2.2),
        height: size.height * 1.3,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
