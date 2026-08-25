import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class ReceptionistAddScreen extends StatelessWidget {
  ReceptionistAddScreen({super.key});

  final controller = Get.put(ReceptionistAddController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Receptionist".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(60.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomInputField(controller: controller.nameController, title: "Name".tr, placeholder: "-Enter-".tr, leading: Icons.person, textInputType: TextInputType.text),
            SizedBox(height: 40.h),
            CustomInputField(controller: controller.usernameController, title: "Username".tr, placeholder: "-Enter-".tr, leading: Icons.account_circle, textInputType: TextInputType.text),
            SizedBox(height: 40.h),
            CustomInputField(controller: controller.passwordController, title: "Password".tr, placeholder: "-Enter-".tr, leading: Icons.lock, textInputType: TextInputType.visiblePassword),
            SizedBox(height: 40.h),
            CustomInputField(controller: controller.mobileController, title: "Mobile (optional)".tr, placeholder: "-Enter-".tr, leading: Icons.phone, textInputType: TextInputType.phone),
            SizedBox(height: 60.h),
            ElevatedButton(onPressed: controller.handleCreate, style: context.theme.elevatedButtonTheme.style, child: Text("Create".tr)),
          ],
        ),
      ),
    );
  }
}
