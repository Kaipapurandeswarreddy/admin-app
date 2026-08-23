import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'controller.dart';

class FeedbackAdminScreen extends StatefulWidget {
  const FeedbackAdminScreen({super.key});

  @override
  State<FeedbackAdminScreen> createState() => _FeedbackAdminScreenState();
}

class _FeedbackAdminScreenState extends State<FeedbackAdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final controller = Get.put(FeedbackAdminController());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    controller.loadFeedback();
  }

  @override
  void dispose() {
    _tabController.dispose();
    Get.delete<FeedbackAdminController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Feedback".tr, style: TextStyle(fontSize: 60.sp, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          labelStyle: TextStyle(fontSize: 42.sp, fontWeight: FontWeight.bold, color: Colors.white),
          unselectedLabelStyle: TextStyle(fontSize: 42.sp, color: Colors.white70),
          tabs: [
            Tab(text: "Driver Ratings (${controller.driverRatings.value.length})"),
            Tab(text: "General (${controller.generalFeedback.value.length})"),
          ],
        ),
      ),
      body: Obx(() => TabBarView(
        controller: _tabController,
        children: [
          _buildList(controller.driverRatings.value, isDriverRating: true),
          _buildList(controller.generalFeedback.value, isDriverRating: false),
        ],
      )),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> items, {required bool isDriverRating}) {
    if (controller.loading.value) {
      return Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.feedback_outlined, size: 192.r, color: Colors.grey.shade300),
            SizedBox(height: 48.h),
            Text("No feedback yet", style: TextStyle(fontSize: 54.sp, color: Colors.grey)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: controller.loadFeedback,
      child: ListView.builder(
        padding: EdgeInsets.all(48.w),
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final item = items[i];
          final rating = (item["rating"] as num?)?.toDouble() ?? 0;
          final content = item["content"] as String? ?? "";
          final userId = item["user_id"] as String? ?? "";
          final driverId = item["driver_id"] as String? ?? "";
          final rideId = item["ride_id"] as String? ?? "";
          final createdAt = item["created_at"] as String? ?? "";

          String dateStr = "";
          if (createdAt.isNotEmpty) {
            try {
              final dt = DateTime.parse(createdAt).toLocal();
              final months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
              final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
              final ampm = dt.hour < 12 ? "AM" : "PM";
              final min = dt.minute.toString().padLeft(2, '0');
              dateStr = "${dt.day} ${months[dt.month - 1]} $hour:$min $ampm";
            } catch (_) {
              dateStr = createdAt;
            }
          }

          return Card(
            margin: EdgeInsets.only(bottom: 36.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(36.r)),
            child: Padding(
              padding: EdgeInsets.all(48.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Row(
                        children: List.generate(5, (j) {
                          return Icon(
                            j < rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 72.r,
                          );
                        }),
                      ),
                      SizedBox(width: 24.w),
                      Text(
                        rating.toStringAsFixed(0),
                        style: TextStyle(fontSize: 48.sp, fontWeight: FontWeight.w600, color: Colors.amber.shade800),
                      ),
                      Spacer(),
                      if (dateStr.isNotEmpty)
                        Text(dateStr, style: TextStyle(fontSize: 36.sp, color: Colors.grey)),
                    ],
                  ),
                  if (isDriverRating && driverId.isNotEmpty) ...[
                    SizedBox(height: 24.h),
                    Text("Driver: $driverId", style: TextStyle(fontSize: 36.sp, color: Colors.grey, fontFamily: 'monospace')),
                    Text("Ride: $rideId", style: TextStyle(fontSize: 36.sp, color: Colors.grey, fontFamily: 'monospace')),
                  ],
                  if (userId.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    Text("User: $userId", style: TextStyle(fontSize: 36.sp, color: Colors.grey, fontFamily: 'monospace')),
                  ],
                  if (content.isNotEmpty) ...[
                    SizedBox(height: 36.h),
                    Text(content, style: TextStyle(fontSize: 45.sp)),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
