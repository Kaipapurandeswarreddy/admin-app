import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalMDListScreen extends StatelessWidget {
  HospitalMDListScreen({super.key});
  final controller = Get.put(HospitalMDListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("MD Logins".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white))),
      body: Obx(() {
        if (controller.mds.value.isEmpty) {
          return Center(child: Text("No MD logins".tr, style: context.textTheme.titleMedium));
        }
        return ListView.separated(
          padding: EdgeInsets.all(30.w),
          itemCount: controller.mds.value.length,
          separatorBuilder: (_, __) => SizedBox(height: 20.h),
          itemBuilder: (context, i) {
            final md = controller.mds.value[i];
            Color statusColor;
            String statusText = md.status;
            if (md.isActive) {
              statusColor = Colors.green;
              statusText = "Active";
            } else if (md.isBanned) {
              statusColor = Colors.red;
              statusText = "Banned";
            } else if (md.isPending) {
              statusColor = Colors.orange;
              statusText = "Pending";
            } else {
              statusColor = Colors.grey;
            }
            return Card(
              child: Padding(
                padding: EdgeInsets.all(30.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(md.name, style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold))),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                          decoration: BoxDecoration(color: statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20.r), border: Border.all(color: statusColor.withOpacity(0.5))),
                          child: Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 28.sp)),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Text("Mobile: ${md.mobile}", style: context.textTheme.labelLarge),
                    if (md.username != null) Text("Username: ${md.username}", style: context.textTheme.labelLarge),
                    Text("Email: ${md.email}", style: context.textTheme.labelMedium!.copyWith(color: Colors.grey)),
                    SizedBox(height: 20.h),
                    Wrap(
                      spacing: 20.w,
                      children: [
                        if (md.isActive)
                          ElevatedButton.icon(
                            onPressed: () => controller.handleBan(md),
                            icon: Icon(Icons.block, size: 36.r),
                            label: Text("Ban".tr),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                          ),
                        if (md.isBanned)
                          ElevatedButton.icon(
                            onPressed: () => controller.handleUnban(md),
                            icon: Icon(Icons.check_circle, size: 36.r),
                            label: Text("Unban".tr),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                          ),
                        ElevatedButton.icon(
                          onPressed: () => controller.handleDelete(md),
                          icon: Icon(Icons.delete, size: 36.r),
                          label: Text("Delete login".tr),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Text("Hospital will be retained on ban/delete.".tr, style: TextStyle(fontSize: 26.sp, color: Colors.grey, fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
