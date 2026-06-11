import 'dart:convert';

import 'package:admin/models/unverified_driver.dart';
import 'package:admin/widgets/dropDown.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:admin/widgets/landscapeZoomableImage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class UnvrfDriverDetailsScreen extends StatelessWidget {
  UnvrfDriverDetailsScreen({super.key, required this.driver});

  final UnverifiedDriver driver;
  final controller = Get.put(UnvrfDriverDetailsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Verify Driver",
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => controller.handleReject(driver.id),
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.red,
              backgroundColor: Colors.white,
              minimumSize: Size.zero,
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 50.w),
            ),
            child: Text("reject".tr),
          ),
          SizedBox(width: 50.w),
        ],
      ),
      body: Scrollbar(
        thickness: 5,
        thumbVisibility: true,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 50.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomInputField(
                controller: TextEditingController(text: driver.name),
                readOnly: true,
                title: "Driver name",
                placeholder: "-Enter-".tr,
                leading: Icons.person,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: TextEditingController(text: driver.mobile),
                readOnly: true,
                title: "Driver number",
                placeholder: "-Enter-".tr,
                leading: Icons.call,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 60.h),
              Text(
                "Portrait Image",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 40.sp,
                ),
                SizedBox(height: 40.h),
                CustomInputField(
                  controller: TextEditingController(text: driver.mobile),
                  readOnly: true,
                  title: "Driver number",
                  placeholder: "-Enter-",
                  leading: Icons.call,
                  textInputType: TextInputType.text,
                ),
                SizedBox(height: 60.h),
                Text(
                  "Portrait Image",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 40.sp,
                  ),
                ),
              ),
              SizedBox(height: 15.h),
              if (driver.dlImage != null) LandscapeZoomableImage(data: base64Decode(driver.dlImage!), height: 800.h),
              SizedBox(height: 15.h),
              CustomInputField(
                controller: controller.dlController,
                title: "Enter DL number",
                placeholder: "-Enter-".tr,
                leading: Icons.keyboard,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 80.h),
              Text(
                "RC Image",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 40.sp,
                ),
              ),
              SizedBox(height: 15.h),
              if (driver.rcImage != null) LandscapeZoomableImage(data: base64Decode(driver.rcImage!), height: 800.h),
              SizedBox(height: 15.h),
              CustomInputField(
                controller: controller.rcController,
                title: "Enter RC number",
                placeholder: "-Enter-".tr,
                leading: Icons.keyboard,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 15.h),
              CustomInputField(
                controller: controller.vehicleController,
                title: "Enter Vehicle registration",
                placeholder: "-Enter-".tr,
                leading: Icons.keyboard,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 15.h),
              Obx(() => CustomDropDown(
                    width: double.maxFinite,
                    leading: Icons.car_crash,
                    title: "Select Ambulance Type",
                    onSelected: (value) => controller.selectedType = value?.value,
                    options: controller.atypes.value.map((a) => DropDownValue(label: a.name, value: a.id)).toList(),
                  )),
              SizedBox(height: 80.h),
              Text(
                "Ambulance Front",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 40.sp,
                ),
                SizedBox(height: 15.h),
                if (driver.dlImage != null) LandscapeZoomableImage(data: base64Decode(driver.dlImage!), height: 800.h),
                SizedBox(height: 15.h),
                CustomInputField(
                  controller: controller.dlController,
                  title: "Enter DL number",
                  placeholder: "-Enter-",
                  leading: Icons.keyboard,
                  textInputType: TextInputType.text,
                ),
              ),
              SizedBox(height: 15.h),
              if (driver.ambInside != null) LandscapeZoomableImage(data: base64Decode(driver.ambInside!), height: 800.h),
              SizedBox(height: 100.h),
              ElevatedButton(
                onPressed: () => controller.handleVerify(driver),
                style: context.theme.elevatedButtonTheme.style,
                child: Row(
                  children: [
                    Spacer(),
                    Icon(Icons.add),
                    SizedBox(width: 40.w),
                    Text("verify".tr),
                    SizedBox(width: 40.w),
                    Icon(Icons.add),
                    Spacer(),
                  ],
                ),
                SizedBox(height: 15.h),
                if (driver.rcImage != null) LandscapeZoomableImage(data: base64Decode(driver.rcImage!), height: 800.h),
                SizedBox(height: 15.h),
                CustomInputField(
                  controller: controller.rcController,
                  title: "Enter RC number",
                  placeholder: "-Enter-",
                  leading: Icons.keyboard,
                  textInputType: TextInputType.text,
                ),
                SizedBox(height: 15.h),
                CustomInputField(
                  controller: controller.vehicleController,
                  title: "Enter Vehicle registration",
                  placeholder: "-Enter-",
                  leading: Icons.keyboard,
                  textInputType: TextInputType.text,
                ),
                SizedBox(height: 15.h),
                Obx(() => CustomDropDown(
                      width: double.maxFinite,
                      leading: Icons.car_crash,
                      title: "Select Ambulance Type",
                      onSelected: (value) => controller.selectedType = value?.value,
                      options: controller.atypes.value.map((a) => DropDownValue(label: a.name, value: a.id)).toList(),
                    )),
                SizedBox(height: 80.h),
                Text(
                  "Ambulance Front",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 40.sp,
                  ),
                ),
                SizedBox(height: 15.h),
                if (driver.ambFront != null) LandscapeZoomableImage(data: base64Decode(driver.ambFront!), height: 800.h),
                SizedBox(height: 80.h),
                Text(
                  "Ambulance Inside",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 40.sp,
                  ),
                ),
                SizedBox(height: 15.h),
                if (driver.ambInside != null) LandscapeZoomableImage(data: base64Decode(driver.ambInside!), height: 800.h),
                SizedBox(height: 100.h),
                ElevatedButton(
                  onPressed: () => controller.handleVerify(driver),
                  style: context.theme.elevatedButtonTheme.style,
                  child: Row(
                    children: [
                      Spacer(),
                      Icon(Icons.add),
                      SizedBox(width: 40.w),
                      Text("Verify"),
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
