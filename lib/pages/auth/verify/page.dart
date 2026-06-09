import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'controller.dart';

class VerifyLoginScreen extends StatelessWidget {
  VerifyLoginScreen({super.key, required this.name, required this.mobileNumber}) {
    controller.mobileNumber = mobileNumber;
  }

  final controller = Get.put(VerifyLoginController());
  final String name;
  final String mobileNumber;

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
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 100.h),
                  Text(
                    "Welcome back,",
                    style: context.textTheme.titleLarge,
                  ),
                  SizedBox(height: 30.h),
                  Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium,
                  ),
                  SizedBox(height: 150.h),
                  TextField(
                    controller: controller.otpController,
                    keyboardType: TextInputType.number,
                    style: context.textTheme.titleMedium,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        gapPadding: 0,
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      filled: true,
                      fillColor: Color(0x6BE7E7E7),
                      prefixIcon: Icon(Icons.timer),
                      prefixIconConstraints: BoxConstraints(
                        minWidth: 200.w,
                      ),
                      prefixIconColor: Colors.black54,
                      labelText: "Enter OTP",
                      labelStyle: context.textTheme.labelMedium,
                    ),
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
                        Text("Login"),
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
                        child: Text("Privacy Policy", style: context.textTheme.labelMedium),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Text("|", style: context.textTheme.labelMedium),
                      ),
                      TextButton(
                        onPressed: () async {
                          await launchUrl(Uri.parse("https://ambigo.in/terms-conditions"));
                        },
                        child: Text("Terms & Conditions", style: context.textTheme.labelMedium),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
