import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalMDPasswordLoginScreen extends StatelessWidget {
  HospitalMDPasswordLoginScreen({super.key});

  final controller = Get.put(HospitalMDPasswordLoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("MD Password Login".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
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
            SizedBox(height: 60.h),
            ElevatedButton(
              onPressed: controller.handleLogin,
              style: context.theme.elevatedButtonTheme.style,
              child: Text("Login".tr),
            ),
          ],
        ),
      ),
    );
  }
}
