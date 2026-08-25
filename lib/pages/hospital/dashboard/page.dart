import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalDashboardScreen extends StatelessWidget {
  HospitalDashboardScreen({super.key});
  final controller = Get.put(HospitalDashboardController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Dashboard".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white))),
      body: Obx(() {
        if (controller.isLoading.value) return Center(child: CircularProgressIndicator());
        return SingleChildScrollView(
          padding: EdgeInsets.all(40.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Welcome, ${controller.mdName.value}", style: context.textTheme.headlineMedium),
              SizedBox(height: 20.h),
              Row(
                children: [
                  _statCard("Incoming", controller.statsIncoming.value.toString(), Colors.orange),
                  SizedBox(width: 20.w),
                  _statCard("Completed", controller.statsCompleted.value.toString(), Colors.blue),
                  SizedBox(width: 20.w),
                  _statCard("Critical", controller.criticalCount.value.toString(), Colors.red),
                ],
              ),
              SizedBox(height: 40.h),
              Text("Recent Incoming Rides", style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
              SizedBox(height: 20.h),
              Obx(() => controller.recentRides.value.isEmpty
                  ? Text("No incoming rides", style: context.textTheme.labelMedium)
                  : Column(
                      children: controller.recentRides.value.take(3).map((r) => Card(child: ListTile(title: Text(r["status"] ?? ""), subtitle: Text(r["pickup_address"] ?? "")))).toList(),
                    )),
            ],
          ),
        );
      }),
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(40.w),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r), border: Border.all(color: Colors.grey[200]!)),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 30.sp)),
            SizedBox(height: 10.h),
            Text(value, style: TextStyle(fontSize: 60.sp, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
