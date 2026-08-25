import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class PendingHospitalListScreen extends StatelessWidget {
  PendingHospitalListScreen({super.key});

  final controller = Get.put(PendingHospitalListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pending Hospitals".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
      ),
      body: Obx(() {
        if (controller.pending.value.isEmpty) {
          return Center(child: Text("No pending hospitals".tr, style: context.textTheme.titleMedium));
        }
        return ListView.separated(
          padding: EdgeInsets.all(30.w),
          itemCount: controller.pending.value.length,
          separatorBuilder: (_, __) => SizedBox(height: 20.h),
          itemBuilder: (context, i) {
            final p = controller.pending.value[i];
            return Card(
              child: ListTile(
                title: Text(p.name, style: context.textTheme.titleMedium),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("MD: ${p.mdNumber} | ${p.city}"),
                    Text("Email: ${p.email}", style: context.textTheme.labelMedium),
                    Text("Created: ${p.createdAt?.toLocal().toString().split('.')[0] ?? ''}", style: context.textTheme.labelSmall),
                  ],
                ),
                trailing: Icon(Icons.chevron_right),
                onTap: () => controller.openDetail(p),
              ),
            );
          },
        );
      }),
    );
  }
}
