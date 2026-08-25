import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/pages/hospital/receptionist/add/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller.dart';

class HospitalHomeScreen extends StatelessWidget {
  HospitalHomeScreen({super.key});

  final controller = Get.put(HospitalHomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Hospital Dashboard".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              try {
                await httpPostRequest(route: "/api/v2/auth/logout", body: {});
              } catch (_) {}
              await prefs.remove("access_token");
              await prefs.remove("refresh_token");
              Get.offAll(() => LoginScreen());
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(60.w),
        child: Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Welcome, ${controller.mdName.value}".tr, style: context.textTheme.headlineMedium),
                SizedBox(height: 20.h),
                Text("Email: ${controller.email.value}", style: context.textTheme.titleMedium),
                Text("Mobile: ${controller.mobile.value}", style: context.textTheme.titleMedium),
                SizedBox(height: 40.h),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(40.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Hospital ID: ${controller.hospitalName.value}", style: context.textTheme.titleMedium),
                        SizedBox(height: 20.h),
                        Text("Manage receptionist accounts for your hospital website.", style: context.textTheme.labelMedium),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 40.h),
                ElevatedButton(
                  onPressed: () async {
                    final res = await Get.to(() => ReceptionistAddScreen());
                    if (res == "created") controller.loadReceptionists();
                  },
                  style: context.theme.elevatedButtonTheme.style,
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.person_add), SizedBox(width: 20.w), Text("Add Receptionist".tr)]),
                ),
                SizedBox(height: 30.h),
                Text("Receptionists".tr, style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                SizedBox(height: 20.h),
                Obx(() => controller.receptionists.value.isEmpty
                    ? Text("No receptionists yet".tr, style: context.textTheme.labelMedium)
                    : Column(
                        children: controller.receptionists.value
                            .map((r) => Card(
                                  child: ListTile(
                                    title: Text(r.username, style: context.textTheme.titleMedium),
                                    subtitle: Text("${r.name} ${r.mobile ?? ''}"),
                                    trailing: IconButton(
                                      icon: Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => controller.handleDeleteReceptionist(r),
                                    ),
                                  ),
                                ))
                            .toList(),
                      )),
              ],
            )),
      ),
    );
  }
}
