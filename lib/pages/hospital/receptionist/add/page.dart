import 'package:admin/models/hospital_staff_role.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class ReceptionistAddScreen extends StatelessWidget {
  ReceptionistAddScreen({super.key});

  final controller = Get.put(ReceptionistAddController());

  void _showQuickCreateRoleDialog(BuildContext context) {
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
              Text("Enter role name as you wish (e.g. Receptionist, Nurse Incharge, ER Desk, etc.)",
                  style: TextStyle(fontSize: 22.sp, color: Colors.grey[700])),
              SizedBox(height: 20.h),
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: "Role Name *".tr,
                  hintText: "e.g. Receptionist".tr,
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
              final ok = await controller.handleQuickCreateRole(nameCtrl.text.trim(), descCtrl.text.trim());
              if (ok) {
                Get.back();
              }
            },
            child: Text("Create & Select".tr),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Staff Member".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(60.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomInputField(
              controller: controller.nameController,
              title: "Full Name".tr,
              placeholder: "-Enter Name-".tr,
              leading: Icons.person,
              textInputType: TextInputType.text,
            ),
            SizedBox(height: 40.h),

            // Staff Role Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Staff Role *".tr,
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w400, fontSize: 40.sp),
                ),
                TextButton.icon(
                  onPressed: () => _showQuickCreateRoleDialog(context),
                  icon: Icon(Icons.add, size: 28.sp),
                  label: Text("New Role".tr, style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Obx(() {
              if (controller.isLoadingRoles.value) {
                return Center(child: Padding(padding: EdgeInsets.all(20.h), child: CircularProgressIndicator()));
              }
              if (controller.roles.value.isEmpty) {
                return Container(
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    border: Border.all(color: Colors.orange.shade200),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              "No roles created yet".tr,
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade900, fontSize: 26.sp),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        "You have not created any staff roles yet. Ambigo allows you to create custom roles as you wish (e.g. Receptionist, Nurse Lead, ER Desk).",
                        style: TextStyle(fontSize: 22.sp, color: Colors.orange.shade900),
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white),
                        onPressed: () => _showQuickCreateRoleDialog(context),
                        icon: Icon(Icons.add),
                        label: Text("Create Role Now".tr),
                      ),
                    ],
                  ),
                );
              }

              return Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Color(0xfff2f2f2),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<HospitalStaffRole>(
                    isExpanded: true,
                    value: controller.selectedRole.value,
                    hint: Text("-Select Role-".tr),
                    items: controller.roles.value.map((role) {
                      return DropdownMenuItem<HospitalStaffRole>(
                        value: role,
                        child: Row(
                          children: [
                            Icon(Icons.badge_outlined, color: Colors.grey[700], size: 30.sp),
                            SizedBox(width: 16.w),
                            Text(role.name, style: TextStyle(fontSize: 30.sp, fontWeight: FontWeight.w500)),
                            if (role.description != null && role.description!.isNotEmpty) ...[
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  "(${role.description})",
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 22.sp, color: Colors.grey[600]),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (role) {
                      controller.selectedRole.value = role;
                    },
                  ),
                ),
              );
            }),

            SizedBox(height: 40.h),
            CustomInputField(
              controller: controller.emailController,
              title: "Email *".tr,
              placeholder: "staff@hospital.com",
              leading: Icons.email,
              textInputType: TextInputType.emailAddress,
            ),
            SizedBox(height: 40.h),
            CustomInputField(
              controller: controller.mobileController,
              title: "Mobile (optional)".tr,
              placeholder: "-Enter Mobile-".tr,
              leading: Icons.phone,
              textInputType: TextInputType.phone,
            ),
            SizedBox(height: 20.h),
            Text(
              "Login credentials will be auto-generated and sent to this email.".tr,
              style: context.textTheme.labelMedium!.copyWith(color: Colors.grey),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                border: Border.all(color: Colors.blue.shade200),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                children: [
                  Icon(Icons.link, color: Colors.blue.shade700, size: 30.sp),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Hospital Portal URL:".tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24.sp, color: Colors.blue.shade900)),
                        SizedBox(height: 4.h),
                        SelectableText(
                          "https://hospital-ambigo.netlify.app",
                          style: TextStyle(fontSize: 24.sp, color: Colors.blue.shade800, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 50.h),
            ElevatedButton(
              onPressed: controller.handleCreate,
              style: context.theme.elevatedButtonTheme.style,
              child: Text("Send Invite".tr),
            ),
          ],
        ),
      ),
    );
  }
}
