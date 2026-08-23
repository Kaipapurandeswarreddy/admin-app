import 'package:admin/models/hospital.dart';
import 'package:admin/pages/hospitals/add/timePicker.dart';
import 'package:admin/widgets/dropDown.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalEditScreen extends StatelessWidget {
  HospitalEditScreen({super.key, required this.hospital}) {
    controller.nameController.text = hospital.name.tr;
    controller.latitudeController.text = hospital.location.latitude.toString();
    controller.longitudeController.text = hospital.location.longitude.toString();
    controller.cityController.text = hospital.city.tr;
    controller.addressController.text = hospital.address.tr;
    controller.selectedSpecialisations = hospital.services;
    controller.openingTime = hospital.timing.start;
    controller.closingTime = hospital.timing.end;
    controller.alwaysOpen.value = hospital.alwaysOpen;
    controller.selectedHospitalType = hospital.hospitalType.isNotEmpty ? hospital.hospitalType : 'private';
  }

  final Hospital hospital;
  final controller = Get.put(HospitalEditController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Update Hospital",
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
                "ID: ${hospital.id}",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 40.sp,
                ),
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.nameController,
                title: "Enter name".tr,
                placeholder: "-Enter-".tr,
                leading: Icons.keyboard,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 40.h),
              Text(
                "Select Specialisation".tr,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 40.sp,
                ),
              ),
              SizedBox(height: 15.h),
              MultiSelectDropdown(
                selectedValues: hospital.services,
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
                onSelectChange: (list) => controller.selectedSpecialisations = list,
              ),
              SizedBox(height: 40.h),
              Text(
                "Hospital Type".tr,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 40.sp,
                ),
              ),
              SizedBox(height: 15.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 30.w),
                decoration: BoxDecoration(
                  color: const Color(0xfff2f2f2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.selectedHospitalType,
                    isExpanded: true,
                    isDense: true,
                    dropdownColor: Colors.white,
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 36.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    items: const [
                      DropdownMenuItem(value: "government", child: Text("Government")),
                      DropdownMenuItem(value: "multi_speciality", child: Text("Multi Speciality")),
                      DropdownMenuItem(value: "private", child: Text("Private")),
                      DropdownMenuItem(value: "clinic", child: Text("Clinic / Nursing Home")),
                      DropdownMenuItem(value: "general", child: Text("General")),
                    ],
                    onChanged: (v) {
                      if (v != null) controller.selectedHospitalType = v;
                    },
                  ),
                ),
              ),
              SizedBox(height: 40.h),
              CustomDropDown(
                controller: controller.cityController,
                width: double.maxFinite,
                leading: Icons.location_on,
                title: "Select city".tr,
                options: [
                  DropDownValue(label: "Anantapur", value: "Anantapur"),
                ],
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.addressController,
                title: "Enter address".tr,
                placeholder: "-Enter-".tr,
                maxLines: 3,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 60.h),
              Text(
                "Enter Location".tr,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 40.sp,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 40.w,
                  vertical: 30.h,
                ),
                child: Column(
                  children: [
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
                          Text("fill_current_location".tr),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    CustomInputField(
                      controller: controller.latitudeController,
                      title: "Latitude".tr,
                      placeholder: "-Enter-".tr,
                      leading: Icons.location_on,
                      textInputType: TextInputType.number,
                    ),
                    CustomInputField(
                      controller: controller.longitudeController,
                      title: "Longitude".tr,
                      placeholder: "-Enter-".tr,
                      leading: Icons.location_on,
                      textInputType: TextInputType.number,
                    ),
                  ],
                ),
              ),
              CustomTimePicker(
                onUpdate: (time) => controller.openingTime = time,
                title: "Opening time:".tr,
                pickedTime: hospital.timing.start,
              ),
              SizedBox(height: 10.h),
              CustomTimePicker(
                onUpdate: (time) => controller.closingTime = time,
                title: "Closing time:".tr,
                pickedTime: hospital.timing.end,
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Obx(() => Checkbox(value: controller.alwaysOpen.value, onChanged: (value) => controller.alwaysOpen.value = value ?? false)),
                  SizedBox(width: 50.w),
                  Text(
                    "Emergency always open".tr,
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                      fontSize: 40.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 60.h),
              ElevatedButton(
                onPressed: () => controller.handleSubmit(hospital.id),
                style: context.theme.elevatedButtonTheme.style,
                child: Row(
                  children: [
                    Spacer(),
                    Icon(Icons.add),
                    SizedBox(width: 40.w),
                    Text("submit".tr),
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
