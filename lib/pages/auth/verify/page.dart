import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';

import 'controller.dart';

class VerifyLoginScreen extends StatelessWidget {
  VerifyLoginScreen({super.key, required this.mobileNumber, this.name = ''}) {
    controller.mobileNumber = mobileNumber;
  }

  final controller = Get.put(VerifyLoginController());
  final String mobileNumber;
  final String name;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Container(
            width: 1.sw,
            height: 1.sh,
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 100.h, horizontal: 100.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 100.h),
                if (name != "")
                  Column(
                    children: [
                      Text(
                        "Welcome back,",
                        style: context.textTheme.titleLarge,
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium,
                      ),
                    ],
                  ),
                SizedBox(height: 100.h),
                Pinput(
                  controller: controller.otpController,
                  length: 6,
                  autofocus: true,
                  defaultPinTheme: PinTheme(
                    width: 120.w,
                    height: 150.h,
                    textStyle: context.textTheme.titleLarge,
                    decoration: BoxDecoration(
                      color: const Color(0x6BE7E7E7),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                  onCompleted: (code) {
                    if (code.length == 6) {
                      controller.handleSubmit();
                    }
                  },
                ),
                SizedBox(height: 200.h),
                Text(
                  "By signing in, you are agreeing to our terms and conditions, privacy policy and user agreement.",
                  style: context.textTheme.labelSmall,
                  textAlign: TextAlign.justify,
                ),
                SizedBox(height: 50.h),
                ElevatedButton(
                  onPressed: controller.handleSubmit,
                  style: context.theme.elevatedButtonTheme.style,
                  child: Row(
                    children: [
                      Spacer(),
                      Icon(Icons.login),
                      SizedBox(width: 40.w),
                      Text("login".tr),
                      Spacer(),
                    ],
                  ),
                ),
                Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () async {
                        await launchUrl(Uri.parse("https://ambigo.in/privacy-policy"));
                      },
                      child: Text("privacy_policy".tr, style: context.textTheme.labelMedium),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text("empty_key".tr, style: context.textTheme.labelMedium),
                    ),
                    TextButton(
                      onPressed: () async {
                        await launchUrl(Uri.parse("https://ambigo.in/terms-conditions"));
                      },
                      child: Text("terms_conditions".tr, style: context.textTheme.labelMedium),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
