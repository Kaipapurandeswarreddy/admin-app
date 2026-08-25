import 'package:admin/pages/hospital_md/login_password/page.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalMDLoginScreen extends StatelessWidget {
  HospitalMDLoginScreen({super.key});

  final controller = Get.put(HospitalMDLoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Hospital MD Login".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(80.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomInputField(
              controller: controller.mobileController,
              title: "MD Mobile Number".tr,
              placeholder: "-Enter-".tr,
              leading: Icons.phone,
              textInputType: TextInputType.phone,
            ),
            SizedBox(height: 40.h),
            Obx(() => ElevatedButton(
                  onPressed: controller.handleRequestOTP,
                  style: context.theme.elevatedButtonTheme.style,
                  child: Text(controller.isOTPSent.value ? "Resend OTP".tr : "Send OTP".tr),
                )),
            SizedBox(height: 60.h),
            CustomInputField(
              controller: controller.otpController,
              title: "OTP".tr,
              placeholder: "-Enter-".tr,
              leading: Icons.lock,
              textInputType: TextInputType.number,
            ),
            SizedBox(height: 60.h),
            ElevatedButton(
              onPressed: controller.handleVerify,
              style: context.theme.elevatedButtonTheme.style,
              child: Text("Verify & Login".tr),
            ),
            SizedBox(height: 40.h),
            TextButton(
              onPressed: () => Get.to(() => HospitalMDPasswordLoginScreen()),
              child: Text("Login with Username & Password".tr, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.primary)),
            ),
          ],
        ),
      ),
    );
  }
}
