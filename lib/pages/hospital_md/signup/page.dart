import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class HospitalMDSignupScreen extends StatelessWidget {
  HospitalMDSignupScreen({super.key});

  final controller = Get.put(HospitalMDSignupController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Hospital MD Signup".tr,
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
                title: "Hospital / MD Name".tr,
                placeholder: "-Enter-".tr,
                leading: Icons.person,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.addressController,
                title: "Hospital Address".tr,
                placeholder: "-Enter-".tr,
                leading: Icons.location_on,
                textInputType: TextInputType.text,
                maxLines: 3,
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.emailController,
                title: "Email ID".tr,
                placeholder: "-Enter-".tr,
                leading: Icons.email,
                textInputType: TextInputType.emailAddress,
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.mdNumberController,
                title: "MD Mobile Number".tr,
                placeholder: "-Enter-".tr,
                leading: Icons.phone,
                textInputType: TextInputType.phone,
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.officialNumberController,
                title: "Official Hospital Number".tr,
                placeholder: "-Enter-".tr,
                leading: Icons.local_hospital,
                textInputType: TextInputType.phone,
              ),
              SizedBox(height: 40.h),
              CustomInputField(
                controller: controller.cityController,
                title: "City".tr,
                placeholder: "-Enter-".tr,
                leading: Icons.location_city,
                textInputType: TextInputType.text,
              ),
              SizedBox(height: 40.h),
              Text(
                "Hospital Location".tr,
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.w400, fontSize: 40.sp),
              ),
              SizedBox(height: 15.h),
              Obx(() => ElevatedButton(
                    onPressed: controller.isFetchingLocation.value ? null : controller.fillCurrentLocation,
                    style: ElevatedButton.styleFrom(
                      elevation: 3,
                      foregroundColor: context.theme.colorScheme.onSurface,
                      backgroundColor: context.theme.colorScheme.surface,
                    ),
                    child: controller.isFetchingLocation.value
                        ? SizedBox(
                            height: 45.w,
                            width: 45.w,
                            child: CircularProgressIndicator(strokeWidth: 2, color: context.theme.colorScheme.onSurface),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.gps_fixed, color: context.theme.colorScheme.onSurface),
                              SizedBox(width: 40.w),
                              Text("Use my location".tr),
                            ],
                          ),
                  )),
              SizedBox(height: 15.h),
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
              SizedBox(height: 40.h),
              Row(
                children: [
                  Expanded(
                    child: CustomInputField(
                      controller: controller.otpController,
                      title: "OTP (sent to MD number)".tr,
                      placeholder: "-Enter-".tr,
                      leading: Icons.lock,
                      textInputType: TextInputType.number,
                    ),
                  ),
                  SizedBox(width: 20.w),
                  Obx(() {
                    final secs = controller.resendSeconds.value;
                    final isCooldown = secs > 0;
                    return ElevatedButton(
                      onPressed: isCooldown ? null : controller.handleRequestOTP,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey[300],
                      ),
                      child: Text(isCooldown ? "Resend in ${secs}s" : (controller.isOTPSent.value ? "Resend OTP".tr : "Send OTP".tr)),
                    );
                  }),
                ],
              ),
              SizedBox(height: 60.h),
              ElevatedButton(
                onPressed: controller.handleSignup,
                style: context.theme.elevatedButtonTheme.style,
                child: Row(
                  children: [
                    Spacer(),
                    Icon(Icons.app_registration),
                    SizedBox(width: 40.w),
                    Text("Submit for Verification".tr),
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
