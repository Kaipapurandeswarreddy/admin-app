import 'package:admin/pages/hospital/receptionist/add/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalReceptionistListScreen extends StatelessWidget {
  HospitalReceptionistListScreen({super.key});
  final controller = Get.put(HospitalReceptionistListController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Receptionists".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white))),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final res = await Get.to(() => ReceptionistAddScreen());
          if (res == "created") controller.loadReceptionists();
        },
        child: Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.receptionists.value.isEmpty) {
          return Center(child: Text("No receptionists yet".tr, style: context.textTheme.titleMedium));
        }
        return ListView.separated(
          padding: EdgeInsets.all(30.w),
          itemCount: controller.receptionists.value.length,
          separatorBuilder: (_, __) => SizedBox(height: 20.h),
          itemBuilder: (context, i) {
            final r = controller.receptionists.value[i];
            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Icon(Icons.person)),
                title: Text(r.username, style: context.textTheme.titleMedium),
                subtitle: Text("${r.name} ${r.mobile ?? ''}"),
                trailing: IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => controller.handleDelete(r)),
              ),
            );
          },
        );
      }),
    );
  }
}
