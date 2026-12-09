import 'package:admin/core/calling/active_call_screen.dart';
import 'package:admin/core/calling/call_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'drawer.dart';
import 'controller.dart';
import 'package:admin/pages/hospital/dashboard/controller.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final controller = Get.put(HomeController());
  final drawerCtrl = Get.put(CustomDrawerController());
  final dashCtrl = Get.put(HospitalDashboardController());

  @override
  Widget build(BuildContext context) {
    drawerCtrl.refreshRole();
    return Obx(() {
      final isMD = drawerCtrl.isHospitalMD.value;
      if (isMD) {
        return Scaffold(
          drawer: CustomDrawer(),
          appBar: AppBar(
            title: Text("ambigo", style: context.textTheme.headlineLarge!.copyWith(fontSize: 60.sp)),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: 30.w),
                child: Center(child: Text("Hospital", style: context.textTheme.headlineSmall)),
              ),
            ],
          ),
          body: Obx(() {
            if (dashCtrl.isLoading.value) return Center(child: CircularProgressIndicator());
            return SingleChildScrollView(
              padding: EdgeInsets.all(40.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ActiveCallFloatingPill(),
                    Text("Welcome, ${dashCtrl.mdName.value}".tr, style: context.textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8.h),
                  Text("Hospital dashboard • live overview".tr, style: context.textTheme.labelMedium!.copyWith(color: Colors.grey)),
                  SizedBox(height: 30.h),
                  Row(
                    children: [
                      _mdStatCard("Incoming".tr, dashCtrl.statsIncoming.value.toString(), Colors.orange, Icons.local_shipping),
                      SizedBox(width: 20.w),
                      _mdStatCard("Completed".tr, dashCtrl.statsCompleted.value.toString(), Colors.blue, Icons.check_circle),
                      SizedBox(width: 20.w),
                      _mdStatCard("Critical".tr, dashCtrl.criticalCount.value.toString(), Colors.red, Icons.warning_amber),
                    ],
                  ),
                  SizedBox(height: 40.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Recent Incoming Rides".tr, style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                      TextButton(onPressed: () => dashCtrl.loadDashboard(), child: Text("Refresh".tr)),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Obx(() {
                    if (dashCtrl.recentRides.value.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(60.w),
                        decoration: BoxDecoration(color: Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(20.r), border: Border.all(color: Color(0xFFFFE4CC))),
                        child: Column(
                          children: [
                            Icon(Icons.inbox_outlined, size: 80.r, color: Colors.orange[300]),
                            SizedBox(height: 20.h),
                            Text("No incoming rides".tr, style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                            SizedBox(height: 10.h),
                            Text("Rides assigned to your hospital will appear here".tr, style: context.textTheme.labelMedium!.copyWith(color: Colors.grey), textAlign: TextAlign.center),
                          ],
                        ),
                      );
                    }
                    return Column(
                      children: dashCtrl.recentRides.value.take(3).map((r) {
                        final m = r as Map;
                        final rideId = (m["id"] ?? m["_id"] ?? "").toString();
                        final status = m["status"]?.toString() ?? "";
                        final pickup = m["pickup_address"]?.toString() ?? "";
                        final lc = m["latest_condition"];
                        return Card(
                          margin: EdgeInsets.only(bottom: 20.h),
                          child: ListTile(
                            leading: Icon(status == "IN_PROGRESS" ? Icons.local_shipping : Icons.pending_actions, color: Colors.orange),
                            title: Text(status, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 32.sp)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(pickup, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 28.sp)),
                                if (lc != null) Text("Condition: ${lc["level"]}", style: TextStyle(color: Colors.red, fontSize: 28.sp, fontWeight: FontWeight.w600)),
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
                      }).toList(),
                    );
                  }),
                  SizedBox(height: 30.h),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Open drawer to explore all modules
                        Scaffold.of(context).openDrawer();
                      },
                      icon: Icon(Icons.menu),
                      label: Text("Open Menu — Staff & Roles • My Hospital • Rides • Analytics".tr, style: TextStyle(fontSize: 30.sp)),
                      style: OutlinedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 30.h)),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      }
      // Default Ambigo admin home (blank with drawer)
      return Scaffold(
        drawer: CustomDrawer(),
        appBar: AppBar(
          title: Text("ambigo", style: context.textTheme.headlineLarge!.copyWith(fontSize: 60.sp)),
          actions: [
            Text("Admin App", style: context.textTheme.headlineSmall),
            SizedBox(width: 20),
          ],
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(60.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ActiveCallFloatingPill(),
                Icon(Icons.dashboard_outlined, size: 120.r, color: Colors.grey[300]),
                SizedBox(height: 30.h),
                Text("Welcome Admin".tr, style: context.textTheme.headlineMedium),
                SizedBox(height: 10.h),
                Text("Open the menu to manage hospitals, drivers, and rides.".tr, style: context.textTheme.labelMedium!.copyWith(color: Colors.grey), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _mdStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(30.w),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r), border: Border.all(color: Colors.grey[200]!), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: Offset(0, 4))]),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14.r)),
              child: Icon(icon, color: color, size: 48.r),
            ),
            SizedBox(height: 16.h),
            Text(value, style: TextStyle(fontSize: 56.sp, fontWeight: FontWeight.w800, color: Colors.black87)),
            SizedBox(height: 6.h),
            Text(label.tr, style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.w600, color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
