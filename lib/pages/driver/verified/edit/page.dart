import 'dart:convert';

import 'package:admin/models/verified_driver.dart';
import 'package:admin/widgets/dropDown.dart';
import 'package:admin/widgets/imageUploadCard.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class VerifiedDriverEditScreen extends StatelessWidget {
  VerifiedDriverEditScreen({super.key, required this.driver}) {
    controller.nameController.text = driver.name;
    controller.mobileController.text = driver.mobile;
    controller.photo = driver.photo;
    controller.vehicleType = driver.vehicleType;
    controller.vehicleController.text = driver.vehicleRegistration;
    if (driver.details != null) {
      controller.poiImage = driver.details?.poiImage;
      controller.rcController.text = driver.details!.rcNumber;
      controller.rcImage = driver.details!.rcImage;
      controller.dlController.text = driver.details!.dlNumber;
      controller.dlImage = driver.details!.dlImage;
    }
  }

  final VerifiedDriver driver;
  final controller = Get.put(VerifiedDriverEditController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Update Driver",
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
              CustomInputField(
                controller: controller.nameController,
                title: "Driver name",
                placeholder: "-Enter-".tr,
                leading: Icons.person,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.mobileController,
                readOnly: true,
                title: "Driver mobile number",
                placeholder: "-Enter-".tr,
                leading: Icons.call,
                textInputType: TextInputType.phone,
              ),
              SizedBox(height: 60.h),
              ImageUploadCard(
                title: "Portrait Image",
                image: base64Decode(driver.photo),
                onImageUpdate: (img) => controller.photo = base64Encode(img),
              ),
              SizedBox(height: 40.h),
              Obx(() => CustomDropDown(
                    controller: TextEditingController(text: controller.atypes.value.firstWhereOrNull((a) => a.id == driver.vehicleType)?.name),
                    width: double.maxFinite,
                    leading: Icons.car_crash,
                    title: "Select Ambulance Type",
                    onSelected: (value) => controller.vehicleType = value?.value,
                    options: controller.atypes.value.map((a) => DropDownValue(label: a.name, value: a.id)).toList(),
                  )),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.vehicleController,
                title: "Enter Vehicle registration",
                placeholder: "-Enter-".tr,
                leading: Icons.keyboard,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 60.h),
              ImageUploadCard(
                title: "Proof of Identity",
                hint: "eg: Aadhar, PAN",
                image: base64Decode(driver.details!.poiImage),
                onImageUpdate: (img) => controller.poiImage = base64Encode(img),
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.rcController,
                title: "Enter RC number",
                placeholder: "-Enter-".tr,
                leading: Icons.keyboard,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 60.h),
              ImageUploadCard(
                title: "RC Image",
                image: base64Decode(driver.details!.rcImage),
                onImageUpdate: (img) => controller.rcImage = base64Encode(img),
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.dlController,
                title: "Enter DL number",
                placeholder: "-Enter-".tr,
                leading: Icons.keyboard,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 60.h),
              ImageUploadCard(
                title: "DL Image",
                image: base64Decode(driver.details!.dlImage),
                onImageUpdate: (img) => controller.dlImage = base64Encode(img),
              ),
              SizedBox(height: 80.h),
              ElevatedButton(
                onPressed: () => controller.handleSubmit(driver.id),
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
                SizedBox(height: 40.h),
                CustomInputField(
                  controller: controller.mobileController,
                  readOnly: true,
                  title: "Driver mobile number",
                  placeholder: "-Enter-",
                  leading: Icons.call,
                  textInputType: TextInputType.phone,
                ),
                SizedBox(height: 60.h),
                ImageUploadCard(
                  title: "Portrait Image",
                  image: base64Decode(driver.photo),
                  onImageUpdate: (img) => controller.photo = base64Encode(img),
                ),
                SizedBox(height: 40.h),
                Obx(() => CustomDropDown(
                      controller: TextEditingController(text: controller.atypes.value.firstWhereOrNull((a) => a.id == driver.vehicleType)?.name),
                      width: double.maxFinite,
                      leading: Icons.car_crash,
                      title: "Select Ambulance Type",
                      onSelected: (value) => controller.vehicleType = value?.value,
                      options: controller.atypes.value.map((a) => DropDownValue(label: a.name, value: a.id)).toList(),
                    )),
                SizedBox(height: 40.h),
                CustomInputField(
                  controller: controller.vehicleController,
                  title: "Enter Vehicle registration",
                  placeholder: "-Enter-",
                  leading: Icons.keyboard,
                  textInputType: TextInputType.text,
                ),
                SizedBox(height: 60.h),
                ImageUploadCard(
                  title: "Proof of Identity",
                  hint: "eg: Aadhar, PAN",
                  image: base64Decode(driver.details!.poiImage),
                  onImageUpdate: (img) => controller.poiImage = base64Encode(img),
                ),
                SizedBox(height: 40.h),
                CustomInputField(
                  controller: controller.rcController,
                  title: "Enter RC number",
                  placeholder: "-Enter-",
                  leading: Icons.keyboard,
                  textInputType: TextInputType.text,
                ),
                SizedBox(height: 60.h),
                ImageUploadCard(
                  title: "RC Image",
                  image: base64Decode(driver.details!.rcImage),
                  onImageUpdate: (img) => controller.rcImage = base64Encode(img),
                ),
                SizedBox(height: 40.h),
                CustomInputField(
                  controller: controller.dlController,
                  title: "Enter DL number",
                  placeholder: "-Enter-",
                  leading: Icons.keyboard,
                  textInputType: TextInputType.text,
                ),
                SizedBox(height: 60.h),
                ImageUploadCard(
                  title: "DL Image",
                  image: base64Decode(driver.details!.dlImage),
                  onImageUpdate: (img) => controller.dlImage = base64Encode(img),
                ),
                SizedBox(height: 80.h),
                ElevatedButton(
                  onPressed: () => controller.handleSubmit(driver.id),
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
