import 'package:admin/models/pending_hospital.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class PendingHospitalDetailScreen extends StatelessWidget {
  PendingHospitalDetailScreen({super.key, required this.pending});

  final PendingHospital pending;
  late final controller = Get.put(PendingHospitalDetailController(pending));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Verify Hospital".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: controller.handleReject,
            child: Text("Reject".tr, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(50.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _field("Hospital Name", pending.name),
            _field("Address", pending.address),
            _field("City", pending.city),
            _field("Email", pending.email),
            _field("MD Mobile", pending.mdNumber),
            _field("Official Hospital Number", pending.officialNumber),
            if (pending.location != null) _field("Location", "${pending.location!.latitude}, ${pending.location!.longitude}"),
            _field("Status", pending.status),
            if (pending.createdAt != null) _field("Submitted", pending.createdAt!.toLocal().toString().split('.')[0]),
            SizedBox(height: 60.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.handleApprove,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 35.h)),
                child: Text("Approve Hospital".tr, style: TextStyle(fontSize: 40.sp, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String title, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 30.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.tr, style: TextStyle(color: Colors.black54, fontSize: 32.sp, fontWeight: FontWeight.w600)),
          SizedBox(height: 10.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(30.w),
            decoration: BoxDecoration(color: Color(0xfff2f2f2), borderRadius: BorderRadius.circular(20.r)),
            child: Text(value.isEmpty ? "-" : value, style: TextStyle(color: Colors.black87, fontSize: 36.sp)),
          ),
        ],
      ),
    );
  }
}
