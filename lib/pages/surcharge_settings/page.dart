import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class SurchargeSettingsScreen extends StatelessWidget {
  SurchargeSettingsScreen({super.key});

  final controller = Get.put(SurchargeSettingsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Surcharge Settings",
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 50.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Extra % applied on top of base + distance fare. 50 = +50% (1.5x). Applies to new bookings and estimates.",
                style: TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w400,
                  fontSize: 38.sp,
                ),
              ),
              SizedBox(height: 60.h),
              _PercentTile(
                controller: controller.emergencyController,
                title: "SOS Emergency extra",
                suffix: "%",
              ),
              SizedBox(height: 40.h),
              _PercentTile(
                controller: controller.nightController,
                title: "Night extra (10 PM - 5 AM)",
                suffix: "%",
              ),
              SizedBox(height: 80.h),
              ElevatedButton(
                onPressed: controller.handleSave,
                style: context.theme.elevatedButtonTheme.style,
                child: Row(
                  children: [
                    Spacer(),
                    Icon(Icons.save),
                    SizedBox(width: 40.w),
                    Text("save".tr),
                    Spacer(),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _PercentTile extends StatelessWidget {
  const _PercentTile({required this.controller, required this.title, required this.suffix});

  final TextEditingController controller;
  final String title;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w400,
            fontSize: 40.sp,
          ),
        ),
        Spacer(),
        SizedBox(
          width: 250.w,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontSize: 40.sp,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.all(0),
            ),
          ),
        ),
        SizedBox(width: 50.w),
        Text(
          suffix,
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w400,
            fontSize: 40.sp,
          ),
        ),
      ],
    );
  }
}
