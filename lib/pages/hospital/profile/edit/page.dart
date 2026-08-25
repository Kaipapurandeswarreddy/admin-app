import 'package:admin/models/hospital.dart';
import 'package:admin/pages/hospitals/add/timePicker.dart';
import 'package:admin/widgets/dropDown.dart';
import 'package:admin/widgets/multiSelectDropDown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalProfileEditScreen extends StatelessWidget {
  HospitalProfileEditScreen({super.key, required this.hospital}) {
    controller = Get.put(HospitalProfileEditController(hospital));
  }

  final Hospital hospital;
  late final HospitalProfileEditController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Hospital".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(50.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Read-only info
            _readonlyField("Hospital Name", hospital.name.tr),
            _readonlyField("City", hospital.city.tr),
            _readonlyField("Address", hospital.address.tr),
            _readonlyField("Type", hospital.hospitalType),
            _readonlyField("Category", hospital.category),
            SizedBox(height: 30.h),
            Text("Timing".tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 36.sp)),
            SizedBox(height: 20.h),
            Obx(() => Row(
                  children: [
                    Checkbox(value: controller.alwaysOpen.value, onChanged: (v) => controller.alwaysOpen.value = v ?? false),
                    SizedBox(width: 20.w),
                    Text("Always Open".tr, style: TextStyle(fontSize: 32.sp)),
                  ],
                )),
            SizedBox(height: 20.h),
            CustomTimePicker(
              title: "Opening time:".tr,
              pickedTime: controller.openingTime,
              onUpdate: (t) => controller.openingTime = t,
            ),
            SizedBox(height: 20.h),
            CustomTimePicker(
              title: "Closing time:".tr,
              pickedTime: controller.closingTime,
              onUpdate: (t) => controller.closingTime = t,
            ),
            SizedBox(height: 40.h),
            Text("Services".tr, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 36.sp)),
            SizedBox(height: 15.h),
            MultiSelectDropdown(
              selectedValues: controller.selectedServices,
              options: [
                DropDownValue(label: "Cardiology", value: "Cardiology"),
                DropDownValue(label: "Orthopedics", value: "Orthopedics"),
                DropDownValue(label: "Gynecology", value: "Gynecology"),
                DropDownValue(label: "Gastroenterology", value: "Gastroenterology"),
                DropDownValue(label: "Neurology", value: "Neurology"),
                DropDownValue(label: "Radiology", value: "Radiology"),
                DropDownValue(label: "Pediatrician", value: "Pediatrician"),
                DropDownValue(label: "General Surgeon", value: "General Surgeon"),
              ],
              onSelectChange: (list) => controller.selectedServices = list,
            ),
            SizedBox(height: 60.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.handleSave,
                style: context.theme.elevatedButtonTheme.style,
                child: Text("Save".tr, style: TextStyle(fontSize: 36.sp, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readonlyField(String title, String value) {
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
            child: Text(value.isEmpty ? "-" : value, style: TextStyle(color: Colors.black54, fontSize: 36.sp)),
          ),
        ],
      ),
    );
  }
}
