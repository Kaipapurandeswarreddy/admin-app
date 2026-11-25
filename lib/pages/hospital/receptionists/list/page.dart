import 'package:admin/models/hospital_staff_role.dart';
import 'package:admin/pages/hospital/receptionist/add/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalReceptionistListScreen extends StatelessWidget {
  HospitalReceptionistListScreen({super.key});
  final controller = Get.put(HospitalReceptionistListController());

  void _showCreateRoleDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text("Create Staff Role".tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 32.sp)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Enter custom role name (e.g. Receptionist, Nurse Incharge, ER Desk, etc.)",
                  style: TextStyle(fontSize: 22.sp, color: Colors.grey[700])),
              SizedBox(height: 20.h),
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: "Role Name *".tr,
                  hintText: "e.g. Receptionist, ER Desk".tr,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r)),
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              SizedBox(height: 20.h),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: "Description (optional)".tr,
                  hintText: "Brief role duties...".tr,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r)),
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text("Cancel".tr),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final ok = await controller.handleCreateRole(nameCtrl.text.trim(), descCtrl.text.trim());
              if (ok) {
                Get.back();
              }
            },
            child: Text("Create Role".tr),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Staff & Roles".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.people_alt_outlined), text: "Staff Members".tr),
              Tab(icon: Icon(Icons.badge_outlined), text: "Roles".tr),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Staff Members
            Obx(() {
              if (controller.receptionists.value.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 100.sp, color: Colors.grey),
                        SizedBox(height: 20.h),
                        Text("No staff members yet".tr, style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                        SizedBox(height: 10.h),
                        Text(
                          "Create roles in the Roles tab first, then invite staff members to access the hospital portal.",
                          textAlign: TextAlign.center,
                          style: context.textTheme.labelMedium!.copyWith(color: Colors.grey[600]),
                        ),
                        SizedBox(height: 30.h),
                        ElevatedButton.icon(
                          icon: Icon(Icons.person_add),
                          label: Text("Add Staff Member".tr),
                          onPressed: () async {
                            final res = await Get.to(() => ReceptionistAddScreen());
                            if (res == "created") {
                              controller.loadReceptionists();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  await controller.loadReceptionists();
                  await controller.loadRoles();
                },
                child: ListView.separated(
                  padding: EdgeInsets.all(30.w),
                  itemCount: controller.receptionists.value.length,
                  separatorBuilder: (_, __) => SizedBox(height: 20.h),
                  itemBuilder: (context, i) {
                    final r = controller.receptionists.value[i];
                    final status = r.status ?? (r.active ? "active" : "invited");
                    final isInvited = status == "invited";
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade50,
                          child: Icon(Icons.person, color: Colors.blue.shade800),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.name.isNotEmpty ? r.name : (r.email ?? r.username),
                                style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                border: Border.all(color: Colors.blue.shade200),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Text(
                                r.role,
                                style: TextStyle(color: Colors.blue.shade800, fontSize: 22.sp, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          SizedBox(height: 4.h),
                          Text("Username: ${r.username}", style: TextStyle(fontWeight: FontWeight.w500)),
                          if (r.email != null) Text("Email: ${r.email}", style: context.textTheme.labelSmall),
                          if (r.mobile != null && r.mobile!.isNotEmpty) Text("Mobile: ${r.mobile}", style: context.textTheme.labelSmall),
                          SizedBox(height: 6.h),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: isInvited ? Colors.orange : Colors.green,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ]),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.send, color: Colors.blue),
                              tooltip: "Resend invite",
                              onPressed: () => controller.handleResendInvite(r),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              tooltip: "Delete staff",
                              onPressed: () => controller.handleDelete(r),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),

            // Tab 2: Roles
            Obx(() {
              if (controller.roles.value.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.badge_outlined, size: 100.sp, color: Colors.grey),
                        SizedBox(height: 20.h),
                        Text("No custom roles created yet".tr, style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                        SizedBox(height: 10.h),
                        Text(
                          "Create your hospital's staff roles here (e.g. Receptionist, Nurse Lead, ER Desk, Ward Admin).",
                          textAlign: TextAlign.center,
                          style: context.textTheme.labelMedium!.copyWith(color: Colors.grey[600]),
                        ),
                        SizedBox(height: 30.h),
                        ElevatedButton.icon(
                          icon: Icon(Icons.add),
                          label: Text("Create First Role".tr),
                          onPressed: () => _showCreateRoleDialog(context),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  await controller.loadRoles();
                },
                child: ListView.separated(
                  padding: EdgeInsets.all(30.w),
                  itemCount: controller.roles.value.length + 1,
                  separatorBuilder: (_, __) => SizedBox(height: 16.h),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Active Roles (${controller.roles.value.length})".tr,
                              style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
                            ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h)),
                              icon: Icon(Icons.add, size: 24.sp),
                              label: Text("Add Role".tr),
                              onPressed: () => _showCreateRoleDialog(context),
                            ),
                          ],
                        ),
                      );
                    }
                    final role = controller.roles.value[i - 1];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal.shade50,
                          child: Icon(Icons.badge, color: Colors.teal.shade800),
                        ),
                        title: Text(role.name, style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                        subtitle: role.description != null && role.description!.isNotEmpty
                            ? Text(role.description!, style: context.textTheme.labelSmall)
                            : Text("Custom role".tr, style: context.textTheme.labelSmall!.copyWith(color: Colors.grey)),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          tooltip: "Delete role",
                          onPressed: () => controller.handleDeleteRole(role),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton.extended(
              onPressed: () async {
                // If on Roles tab or no roles, prompt role creation or navigate
                final res = await Get.to(() => ReceptionistAddScreen());
                if (res == "created") {
                  controller.loadReceptionists();
                }
              },
              icon: Icon(Icons.person_add),
              label: Text("Add Staff".tr),
            );
          },
        ),
      ),
    );
  }
}
