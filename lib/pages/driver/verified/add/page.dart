import 'dart:convert';

import 'package:admin/widgets/dropDown.dart';
import 'package:admin/widgets/imageUploadCard.dart';
import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class VerifiedDriverAddScreen extends StatelessWidget {
  VerifiedDriverAddScreen({super.key});

  final controller = Get.put(VerifiedDriverAddController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Add Driver",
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
                title: "Driver mobile number",
                placeholder: "-Enter-".tr,
                leading: Icons.call,
                textInputType: TextInputType.phone,
              ),
              SizedBox(height: 60.h),
              ImageUploadCard(
                title: "Portrait Image",
                onImageUpdate: (img) => controller.photo = base64Encode(img),
              ),
              SizedBox(height: 40.h),
              Obx(() => CustomDropDown(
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
                onImageUpdate: (img) => controller.dlImage = base64Encode(img),
              ),
              SizedBox(height: 80.h),
              ElevatedButton(
                onPressed: controller.handleSubmit,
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
                  title: "Driver mobile number",
                  placeholder: "-Enter-",
                  leading: Icons.call,
                  textInputType: TextInputType.phone,
                ),
                SizedBox(height: 60.h),
                ImageUploadCard(
                  title: "Portrait Image",
                  onImageUpdate: (img) => controller.photo = base64Encode(img),
                ),
                SizedBox(height: 40.h),
                Obx(() => CustomDropDown(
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
                  onImageUpdate: (img) => controller.dlImage = base64Encode(img),
                ),
                SizedBox(height: 80.h),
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
