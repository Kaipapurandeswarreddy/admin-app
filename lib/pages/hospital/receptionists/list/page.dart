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
            final status = r.status ?? (r.active ? "active" : "invited");
            final isInvited = status == "invited";
            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Icon(Icons.person)),
                title: Text(r.email ?? r.username, style: context.textTheme.titleMedium),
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
                  IconButton(icon: Icon(Icons.send, color: Colors.blue), tooltip: "Resend invite", onPressed: () => controller.handleResendInvite(r)),
                  IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => controller.handleDelete(r)),
                ]),
              ),
            );
          },
        );
      }),
    );
  }
}
