import 'package:admin/utils/accountDeletion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

import 'edit/page.dart';

class HospitalProfileScreen extends StatelessWidget {
  HospitalProfileScreen({super.key});
  final controller = Get.put(HospitalProfileController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Hospital".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: Colors.white),
            onPressed: () async {
              final h = controller.hospital.value;
              if (h != null) {
                final res = await Get.to(() => HospitalProfileEditScreen(hospital: h));
                if (res == "updated") controller.loadProfile();
              }
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) return Center(child: CircularProgressIndicator());
        final h = controller.hospital.value;
        if (h == null) return Center(child: Text("No hospital found".tr));
        return SingleChildScrollView(
          padding: EdgeInsets.all(40.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _field("Hospital Name", h.name.tr),
              _field("City", h.city.tr),
              _field("Address", h.address.tr),
              _field("Type", h.hospitalType),
              _field("Category", h.category),
              _field("Always Open", h.alwaysOpen ? "Yes" : "No"),
              _field("Timing", "${h.timing.start} - ${h.timing.end}"),
              SizedBox(height: 10.h),
              Text("Services", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 32.sp)),
              Wrap(spacing: 10.w, children: h.services.map((s) => Chip(label: Text(s))).toList()),
              SizedBox(height: 50.h),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => startAdminAccountDeletionFlow(context),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: Text("Delete Account".tr),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
                    padding: EdgeInsets.symmetric(vertical: 28.h),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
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
            child: Text(value.isEmpty ? "-" : value, style: TextStyle(fontSize: 36.sp)),
          ),
        ],
      ),
    );
  }
}
