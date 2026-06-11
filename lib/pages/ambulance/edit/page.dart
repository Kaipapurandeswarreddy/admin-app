import 'dart:convert';

import 'package:admin/models/ambulance_types.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'controller.dart';

class AmbulanceEditScreen extends StatelessWidget {
  AmbulanceEditScreen({super.key, required this.ambulanceType}) {
    controller.nameController.text = ambulanceType.name;
    controller.imageData.value = base64Decode(ambulanceType.photo);
    controller.baseFareController.text = ambulanceType.baseFare.toString();
    controller.firstFareController.text = ambulanceType.pricingTier[0].costPerKm.toString();
    controller.secondFareController.text = ambulanceType.pricingTier[1].costPerKm.toString();
    controller.thirdFareController.text = ambulanceType.pricingTier[2].costPerKm.toString();
    controller.fourthFareController.text = ambulanceType.pricingTier[3].costPerKm.toString();
    controller.helperIncluded.value = ambulanceType.helperIncluded;
    controller.otpRequired.value = ambulanceType.otpRequired;
    controller.driverShareController.text = ambulanceType.driverShare.toString();
    controller.listingThresholdController.text = ambulanceType.listingThreshold.toString();
  }

  final AmbulanceType ambulanceType;
  final controller = Get.put(AmbulanceEditController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Update Ambulance Type",
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 50.w),
          child: Column(
            children: [
              Text(
                "ID: ${ambulanceType.id}",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: 40.sp,
                ),
              ),
            ),
            SizedBox(height: 50.h),
            CustomInputField(
              controller: controller.nameController,
              title: "Enter name".tr,
              placeholder: "-Enter-".tr,
              leading: Icons.keyboard,
              textInputType: TextInputType.text,
            ),
            SizedBox(height: 100.h),
            Row(
              children: [
                Obx(
                  () => controller.imageData.value != null
                      ? Image.memory(controller.imageData.value!, height: 100.h, width: 100.h)
                      : Text(
                          "Pick Image".tr,
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                            fontSize: 40.sp,
                          ),
                        ),
                ),
                Spacer(),
                IconButton(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(source: ImageSource.camera);
                    if (picked != null) {
                      final bytes = await picked.readAsBytes();
                      controller.imageData.value = bytes;
                    }
                  },
                  icon: Icon(Icons.camera_alt),
                ),
                IconButton(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(source: ImageSource.gallery);
                    if (picked != null) {
                      final bytes = await picked.readAsBytes();
                      controller.imageData.value = bytes;
                    }
                  },
                  icon: Icon(Icons.image_outlined),
                ),
              ],
            ),
            SizedBox(height: 150.h),
            CostingTile(controller: controller.baseFareController, title: "Base Fare".tr, suffix: "rs       "),
            SizedBox(height: 40.h),
            CostingTile(controller: controller.firstFareController, title: "Below 3 km".tr, suffix: "rs/km"),
            SizedBox(height: 40.h),
            CostingTile(controller: controller.secondFareController, title: "From 3 - 10 km".tr, suffix: "rs/km"),
            SizedBox(height: 40.h),
            CostingTile(controller: controller.thirdFareController, title: "From 10 - 30 km".tr, suffix: "rs/km"),
            SizedBox(height: 40.h),
            CostingTile(controller: controller.fourthFareController, title: "Above 30 km".tr, suffix: "rs/km"),
            SizedBox(height: 50.h),
            Row(
              children: [
                Obx(() => Checkbox(value: controller.helperIncluded.value, onChanged: (value) => controller.helperIncluded.value = value ?? false)),
                SizedBox(width: 50.w),
                Text(
                  "Helper included".tr,
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 40.sp,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Obx(() => Checkbox(value: controller.otpRequired.value, onChanged: (value) => controller.otpRequired.value = value ?? false)),
                SizedBox(width: 50.w),
                Text(
                  "OTP Required".tr,
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 40.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 40.h),
            CostingTile(controller: controller.driverShareController, title: "Driver Share (1-100)".tr, suffix: "%"),
            SizedBox(height: 40.h),
            CostingTile(controller: controller.listingThresholdController, title: "Distance threshold for\nlisting available rides", suffix: "km"),
            SizedBox(height: 80.h),
            ElevatedButton(
              onPressed: () => controller.handleSubmit(ambulanceType.id),
              style: context.theme.elevatedButtonTheme.style,
              child: Row(
                children: [
                  Obx(
                    () => controller.imageData.value != null
                        ? Image.memory(controller.imageData.value!, height: 100.h, width: 100.h)
                        : Text(
                            "Pick Image",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: 40.sp,
                            ),
                          ),
                  ),
                  Spacer(),
                  Icon(Icons.add),
                  SizedBox(width: 40.w),
                  Text("submit".tr),
                  SizedBox(width: 40.w),
                  Icon(Icons.add),
                  Spacer(),
                ],
              ),
              SizedBox(height: 150.h),
              CostingTile(controller: controller.baseFareController, title: "Base Fare", suffix: "rs       "),
              SizedBox(height: 40.h),
              CostingTile(controller: controller.firstFareController, title: "Below 3 km", suffix: "rs/km"),
              SizedBox(height: 40.h),
              CostingTile(controller: controller.secondFareController, title: "From 3 - 10 km", suffix: "rs/km"),
              SizedBox(height: 40.h),
              CostingTile(controller: controller.thirdFareController, title: "From 10 - 30 km", suffix: "rs/km"),
              SizedBox(height: 40.h),
              CostingTile(controller: controller.fourthFareController, title: "Above 30 km", suffix: "rs/km"),
              SizedBox(height: 50.h),
              Row(
                children: [
                  Obx(() => Checkbox(value: controller.helperIncluded.value, onChanged: (value) => controller.helperIncluded.value = value ?? false)),
                  SizedBox(width: 50.w),
                  Text(
                    "Helper included",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                      fontSize: 40.sp,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Obx(() => Checkbox(value: controller.otpRequired.value, onChanged: (value) => controller.otpRequired.value = value ?? false)),
                  SizedBox(width: 50.w),
                  Text(
                    "OTP Required",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                      fontSize: 40.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 40.h),
              CostingTile(controller: controller.driverShareController, title: "Driver Share (1-100)", suffix: "%"),
              SizedBox(height: 40.h),
              CostingTile(controller: controller.listingThresholdController, title: "Distance threshold for\nlisting available rides", suffix: "km"),
              SizedBox(height: 80.h),
              ElevatedButton(
                onPressed: () => controller.handleSubmit(ambulanceType.id),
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
    );
  }
}

class CostingTile extends StatelessWidget {
  const CostingTile({super.key, required this.controller, required this.title, required this.suffix});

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
