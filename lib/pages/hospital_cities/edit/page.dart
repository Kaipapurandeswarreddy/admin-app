import 'package:admin/models/hospital_city.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalCityEditScreen extends StatelessWidget {
  HospitalCityEditScreen({super.key, required this.city}) {
    controller.prefill(city);
  }

  final HospitalCity city;
  final controller = Get.put(HospitalCityEditController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Edit Service Area",
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
      ),
      body: Scrollbar(
        thickness: 5,
        thumbVisibility: true,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 50.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "ID: ${city.id}",
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.w400, fontSize: 40.sp),
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.nameController,
                title: "City name",
                placeholder: "-Enter-",
                leading: Icons.location_city,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 40.h),
              Text(
                "Area center (used to seed hospitals from Google)",
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.w400, fontSize: 40.sp),
              ),
              SizedBox(height: 15.h),
              ElevatedButton(
                onPressed: controller.fillCurrentLocation,
                style: ElevatedButton.styleFrom(
                  elevation: 3,
                  foregroundColor: context.theme.colorScheme.onSurface,
                  backgroundColor: context.theme.colorScheme.surface,
                  padding: EdgeInsets.symmetric(vertical: 0, horizontal: 0),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.gps_fixed, color: context.theme.colorScheme.onSurface),
                    SizedBox(width: 40.w),
                    Text("Use my location"),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              CustomInputField(
                controller: controller.latitudeController,
                title: "Latitude",
                placeholder: "-Enter-",
                leading: Icons.location_on,
                textInputType: TextInputType.number,
              ),
              CustomInputField(
                controller: controller.longitudeController,
                title: "Longitude",
                placeholder: "-Enter-",
                leading: Icons.location_on,
                textInputType: TextInputType.number,
              ),
              SizedBox(height: 10.h),
              CustomInputField(
                controller: controller.radiusController,
                title: "Search radius (km)",
                placeholder: "-Enter-",
                leading: Icons.radar,
                textInputType: TextInputType.number,
              ),
              CustomInputField(
                controller: controller.capController,
                title: "Max per category (5-60, default 40)",
                placeholder: "40",
                leading: Icons.numbers,
                textInputType: TextInputType.number,
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Obx(() => Checkbox(value: controller.enabled.value, onChanged: (value) => controller.enabled.value = value ?? false)),
                  SizedBox(width: 50.w),
                  Text(
                    "Enabled (seed hospitals)",
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.w400, fontSize: 40.sp),
                  ),
                ],
              ),
              SizedBox(height: 60.h),
              ElevatedButton(
                onPressed: () => controller.handleSubmit(city.id),
                style: context.theme.elevatedButtonTheme.style,
                child: Row(
                  children: [
                    Spacer(),
                    Icon(Icons.add),
                    SizedBox(width: 40.w),
                    Text("submit"),
                    SizedBox(width: 40.w),
                    Icon(Icons.add),
                    Spacer(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
