import 'package:admin/core/calling/call_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalRidesScreen extends StatelessWidget {
  HospitalRidesScreen({super.key});
  final controller = Get.put(HospitalRidesController());

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Rides".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 38.sp),
            unselectedLabelStyle: TextStyle(fontSize: 34.sp),
            tabs: [Tab(text: "Incoming".tr), Tab(text: "History".tr)],
          ),
        ),
        body: TabBarView(
          children: [
            _incomingTab(),
            _historyTab(),
          ],
        ),
      ),
    );
  }

  Widget _incomingTab() {
    return Obx(() {
      if (controller.isLoadingIncoming.value) return Center(child: CircularProgressIndicator());
      if (controller.incoming.value.isEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.all(80.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inbox_outlined, size: 120.r, color: Colors.grey[400]),
                SizedBox(height: 30.h),
                Text("No incoming rides".tr, style: TextStyle(fontSize: 42.sp, fontWeight: FontWeight.w600, color: Colors.black87)),
                SizedBox(height: 16.h),
                Text("Rides assigned to your hospital will appear here".tr, style: TextStyle(fontSize: 32.sp, color: Colors.grey), textAlign: TextAlign.center),
              ],
            ),
          ),
        );
      }
      return ListView.separated(
        padding: EdgeInsets.all(30.w),
        itemCount: controller.incoming.value.length,
        separatorBuilder: (_, __) => SizedBox(height: 20.h),
        itemBuilder: (ctx, i) {
          final r = controller.incoming.value[i] as Map;
          final rideId = (r["id"] ?? r["_id"] ?? "").toString();
          final lc = r["latest_condition"];
          return Card(
            child: ListTile(
              title: Text(r["status"]?.toString() ?? "", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Pickup: ${r["pickup_address"] ?? ''}"),
                  Text("Drop: ${r["drop_address"] ?? ''}"),
                  if (lc != null) Text("Condition: ${lc["level"]}", style: TextStyle(color: Colors.red)),
                ],
              ),
              trailing: rideId.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Triage Video Call',
                      icon: const Icon(Icons.videocam_rounded, color: Color(0xFF16A34A)),
                      onPressed: () => CallCoordinator.instance.startTriageCall(rideId),
                    ),
            ),
          );
        },
      );
    });
  }

  Widget _historyTab() {
    return Obx(() {
      if (controller.isLoadingHistory.value) return Center(child: CircularProgressIndicator());
      if (controller.history.value.isEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.all(80.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.history, size: 120.r, color: Colors.grey[400]),
                SizedBox(height: 30.h),
                Text("No history".tr, style: TextStyle(fontSize: 42.sp, fontWeight: FontWeight.w600, color: Colors.black87)),
                SizedBox(height: 16.h),
                Text("Completed rides will appear here".tr, style: TextStyle(fontSize: 32.sp, color: Colors.grey), textAlign: TextAlign.center),
              ],
            ),
          ),
        );
      }
      return ListView.separated(
        padding: EdgeInsets.all(30.w),
        itemCount: controller.history.value.length,
        separatorBuilder: (_, __) => SizedBox(height: 20.h),
        itemBuilder: (ctx, i) {
          final r = controller.history.value[i] as Map;
          return Card(
            child: ListTile(
              title: Text(r["status"]?.toString() ?? ""),
              subtitle: Text("Pickup: ${r["pickup_address"] ?? ''}\nDrop: ${r["drop_address"] ?? ''}"),
            ),
          );
        },
      );
    });
  }
}
