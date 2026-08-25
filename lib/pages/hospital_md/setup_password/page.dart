import 'package:admin/pages/hospital_md/login_password/page.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalMDSetupPasswordScreen extends StatelessWidget {
  HospitalMDSetupPasswordScreen({super.key});

  final controller = Get.put(HospitalMDSetupPasswordController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Create Username & Password".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(80.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomInputField(
              controller: controller.usernameController,
              title: "Username".tr,
              placeholder: "-Enter-".tr,
              leading: Icons.person,
              textInputType: TextInputType.text,
            ),
            SizedBox(height: 40.h),
            CustomInputField(
              controller: controller.passwordController,
              title: "Password".tr,
              placeholder: "-Enter-".tr,
              leading: Icons.lock,
              textInputType: TextInputType.visiblePassword,
            ),
            SizedBox(height: 40.h),
            CustomInputField(
              controller: controller.confirmController,
              title: "Confirm Password".tr,
              placeholder: "-Enter-".tr,
              leading: Icons.lock_outline,
              textInputType: TextInputType.visiblePassword,
            ),
            SizedBox(height: 60.h),
            ElevatedButton(
              onPressed: () async {
                final ok = await controller.handleSetup();
                if (ok) Get.offAll(() => HospitalMDPasswordLoginScreen());
              },
              style: context.theme.elevatedButtonTheme.style,
              child: Text("Create Account".tr),
            ),
          ],
        ),
      ),
    );
  }
}
