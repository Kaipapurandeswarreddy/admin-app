import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class LegalFooter extends StatelessWidget {
  const LegalFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}
