import 'package:admin/widgets/dropDown.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';
import 'timePicker.dart';

class HospitalAddScreen extends StatelessWidget {
  HospitalAddScreen({super.key});

  final controller = Get.put(HospitalAddController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Add Hospital",
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Scrollbar(
          thickness: 5,
          thumbVisibility: true,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 50.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomInputField(
                  controller: controller.nameController,
                  title: "Enter name",
                  placeholder: "-Enter-",
                  leading: Icons.keyboard,
                  textInputType: TextInputType.text,
                ),
                SizedBox(height: 40.h),
                Text(
                  "Select Specialisation",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 40.sp,
                  ),
                ),
                SizedBox(height: 15.h),
                MultiSelectDropdown(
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
                CustomDropDown(
                  controller: controller.cityController,
                  width: double.maxFinite,
                  leading: Icons.location_on,
                  title: "Select city",
                  options: [
                    DropDownValue(label: "Anantapur", value: "Anantapur"),
                  ],
                ),
                SizedBox(height: 40.h),
                CustomInputField(
                  controller: controller.addressController,
                  title: "Enter address",
                  placeholder: "-Enter-",
                  maxLines: 3,
                  textInputType: TextInputType.text,
                ),
                SizedBox(height: 60.h),
                Text(
                  "Enter Location",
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
                            Text("Fill current location"),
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
                    ],
                  ),
                ),
                CustomTimePicker(
                  onUpdate: (time) => controller.openingTime = time,
                  title: "Opening time:",
                ),
                SizedBox(height: 10.h),
                CustomTimePicker(
                  onUpdate: (time) => controller.closingTime = time,
                  title: "Closing time:",
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Obx(() => Checkbox(value: controller.alwaysOpen.value, onChanged: (value) => controller.alwaysOpen.value = value ?? false)),
                    SizedBox(width: 50.w),
                    Text(
                      "Emergency always open",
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
                  onPressed: controller.handleSubmit,
                  style: context.theme.elevatedButtonTheme.style,
                  child: Row(
                    children: [
                      Spacer(),
                      Icon(Icons.add),
                      SizedBox(width: 40.w),
                      Text("Submit"),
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
      ),
    );
  }
}
