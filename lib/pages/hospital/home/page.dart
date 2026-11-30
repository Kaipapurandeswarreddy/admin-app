import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/pages/hospital/receptionist/add/page.dart';
import 'package:admin/utils/accountDeletion.dart';
import 'package:admin/utils/authToken.dart';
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
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) async {
              if (value == 'logout') {
                final prefs = await SharedPreferences.getInstance();
                try {
                  await httpPostRequest(route: "/api/v2/auth/logout", body: {});
                } catch (_) {}
                await prefs.remove("access_token");
                await prefs.remove("refresh_token");
                resetAuthTokenCache();
                Get.deleteAll(force: true);
                Get.offAll(() => LoginScreen());
              } else if (value == 'delete') {
                await startAdminAccountDeletionFlow(context);
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.black87),
                    const SizedBox(width: 12),
                    Text("Logout".tr),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    const Icon(Icons.delete_forever_outlined, color: Color(0xFFDC2626)),
                    const SizedBox(width: 12),
                    Text(
                      "Delete Account".tr,
                      style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
                        Text("Manage staff accounts and custom roles for your hospital website.", style: context.textTheme.labelMedium),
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
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.person_add), SizedBox(width: 20.w), Text("Add Staff Member".tr)]),
                ),
                SizedBox(height: 30.h),
                Text("Hospital Staff".tr, style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                SizedBox(height: 20.h),
                Obx(() => controller.receptionists.value.isEmpty
                    ? Text("No staff members yet".tr, style: context.textTheme.labelMedium)
                    : Column(
                        children: controller.receptionists.value
                            .map((r) {
                              final status = r.status ?? (r.active ? "active" : "invited");
                              final isInvited = status == "invited";
                              return Card(
                                child: ListTile(
                                  title: Row(
                                    children: [
                                      Expanded(child: Text(r.email ?? r.username, style: context.textTheme.titleMedium)),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                                        decoration: BoxDecoration(color: Colors.blue.shade50, border: Border.all(color: Colors.blue.shade200), borderRadius: BorderRadius.circular(12.r)),
                                        child: Text(r.role, style: TextStyle(color: Colors.blue.shade800, fontSize: 22.sp, fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text("Username: ${r.username}"),
                                    Text("${r.name} ${r.mobile ?? ''}", style: context.textTheme.labelSmall),
                                    Container(
                                      margin: EdgeInsets.only(top: 6.h),
                                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                                      decoration: BoxDecoration(color: isInvited ? Colors.orange : Colors.green, borderRadius: BorderRadius.circular(12.r)),
                                      child: Text(status.toUpperCase(), style: TextStyle(color: Colors.white, fontSize: 22.sp)),
                                    ),
                                  ]),
                                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                    IconButton(icon: Icon(Icons.send, color: Colors.blue), tooltip: "Resend", onPressed: () => controller.handleResendInvite(r)),
                                    IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => controller.handleDeleteReceptionist(r)),
                                  ]),
                                ),
                              );
                            })
                            .toList(),
                      )),
              ],
            )),
      ),
    );
  }
}
