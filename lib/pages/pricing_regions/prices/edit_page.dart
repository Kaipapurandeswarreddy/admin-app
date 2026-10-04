import 'package:admin/models/ambulance_types.dart';
import 'package:admin/models/pricing_region.dart';
import 'package:admin/pages/pricing_regions/prices/controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class RegionPriceEditScreen extends StatelessWidget {
  RegionPriceEditScreen({super.key, required this.region, required this.ambType, required this.initial})
      : controller = Get.put(RegionPriceEditController(region, ambType, initial), tag: "${region.id}_${ambType.id}");

  final PricingRegion region;
  final AmbulanceType ambType;
  final RegionPrice initial;
  final RegionPriceEditController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("${region.name} / ${ambType.name}", style: context.textTheme.headlineMedium!.copyWith(color: Colors.white))),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 50.w),
        child: Column(
          children: [
            CostingRow(controller: controller.baseFareController, title: "Base Fare", suffix: "rs"),
            SizedBox(height: 20.h),
            CostingRow(controller: controller.slab0, title: "Below 3 km", suffix: "rs/km"),
            SizedBox(height: 20.h),
            CostingRow(controller: controller.slab1, title: "From 3 - 10 km", suffix: "rs/km"),
            SizedBox(height: 20.h),
            CostingRow(controller: controller.slab2, title: "From 10 - 30 km", suffix: "rs/km"),
            SizedBox(height: 20.h),
            CostingRow(controller: controller.slab3, title: "Above 30 km", suffix: "rs/km"),
            SizedBox(height: 20.h),
            Row(children: [
              Obx(() => Checkbox(value: controller.helperIncluded.value, onChanged: (v) => controller.helperIncluded.value = v ?? false)),
              Text("Helper included"),
            ]),
            Row(children: [
              Obx(() => Checkbox(value: controller.otpRequired.value, onChanged: (v) => controller.otpRequired.value = v ?? false)),
              Text("OTP Required"),
            ]),
            CostingRow(controller: controller.driverShareController, title: "Driver Share (1-100)", suffix: "%"),
            SizedBox(height: 20.h),
            CostingRow(controller: controller.listingController, title: "Listing threshold", suffix: "km"),
            SizedBox(height: 30.h),
            ElevatedButton(onPressed: controller.handleSave, child: Text("Save ${region.name} price")),
          ],
        ),
      ),
    );
  }
}

class CostingRow extends StatelessWidget {
  const CostingRow({super.key, required this.controller, required this.title, required this.suffix});
  final TextEditingController controller;
  final String title;
  final String suffix;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title)),
        SizedBox(width: 250.w, child: TextField(controller: controller, keyboardType: TextInputType.number, textAlign: TextAlign.center)),
        SizedBox(width: 20.w),
        Text(suffix),
      ],
    );
  }
}
