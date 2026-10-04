import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/pages/hospital_md/signup/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'controller.dart';

class HospitalMDPendingScreen extends StatelessWidget {
  HospitalMDPendingScreen({super.key, required this.mobile});

  final String mobile;
  late final controller = Get.put(HospitalMDPendingController(mobile));

  Widget _stepCircle(int index, int current, bool isRejected) {
    final isDone = index < current;
    final isActive = index == current;
    final isLastRejected = isRejected && index == 1 && current == 1;
    Color bg;
    IconData icon;
    if (isLastRejected) {
      bg = Colors.red;
      icon = Icons.close;
    } else if (isDone || isActive) {
      bg = isActive && !isDone ? const Color(0xFFFF520D) : Colors.green;
      icon = isDone ? Icons.check : Icons.hourglass_top;
    } else {
      bg = Colors.grey.shade400;
      icon = Icons.circle_outlined;
    }
    return Container(
      width: 72.w,
      height: 72.w,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 32.w),
    );
  }

  Widget _stepLine(int index, int current, bool isRejected) {
    final filled = index < current;
    final color = isRejected && index == 1 ? Colors.red : (filled ? Colors.green : Colors.grey.shade300);
    return Expanded(child: Container(height: 6.h, color: color));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text("Application Status".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
        ),
      body: Obx(() {
        final step = controller.currentStep;
        final rejected = controller.isRejected;
        final approved = controller.isApproved;
        String title;
        String subtitle;
        if (approved) {
          title = "Approved!".tr;
          subtitle = "Your hospital has been approved. Log in via Hospital MD Login in the Ambigo app.".tr;
        } else if (rejected) {
          title = "Rejected".tr;
          subtitle = controller.rejectionReason.value ?? "Your application was rejected. You can correct details and re-apply.".tr;
        } else if (step == 1) {
          title = "Under Verification".tr;
          subtitle = "Admin is checking your hospital details. You will receive an email after review.".tr;
        } else {
          title = "Submitted".tr;
          subtitle = "Your application has been submitted.".tr;
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(40.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 20.h),
              Text("Mobile: $mobile", style: context.textTheme.titleMedium, textAlign: TextAlign.center),
              SizedBox(height: 40.h),
              // Flipkart-style horizontal stepper
              Row(
                children: [
                  Column(children: [_stepCircle(0, step, rejected), SizedBox(height: 12.h), Text("Submitted".tr, style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.w600))]),
                  _stepLine(0, step, rejected),
                  Column(children: [_stepCircle(1, step, rejected), SizedBox(height: 12.h), Text("Admin Check".tr, style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.w600))]),
                  _stepLine(1, step, rejected),
                  Column(children: [_stepCircle(2, step, rejected), SizedBox(height: 12.h), Text("Approved".tr, style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.w600))]),
                ],
              ),
              SizedBox(height: 50.h),
              Container(
                padding: EdgeInsets.all(32.w),
                decoration: BoxDecoration(color: approved ? const Color(0xFFF0FDF4) : rejected ? const Color(0xFFFEF2F2) : const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(16.r), border: Border.all(color: approved ? Colors.green : rejected ? Colors.red : const Color(0xFFFF520D))),
                child: Column(
                  children: [
                    Icon(approved ? Icons.verified : rejected ? Icons.cancel : Icons.pending, color: approved ? Colors.green : rejected ? Colors.red : const Color(0xFFFF520D), size: 64.w),
                    SizedBox(height: 16.h),
                    Text(title, style: context.textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold, color: approved ? Colors.green : rejected ? Colors.red : const Color(0xFFFF520D))),
                    SizedBox(height: 12.h),
                    Text(subtitle, style: context.textTheme.bodyMedium, textAlign: TextAlign.center),
                    if (rejected && controller.rejectionReason.value != null) ...[
                      SizedBox(height: 12.h),
                      Container(padding: EdgeInsets.all(20.w), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r)), child: Text("Reason: ${controller.rejectionReason.value}", style: TextStyle(color: Colors.red.shade700, fontSize: 28.sp))),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 32.h),
              if (!approved && !rejected)
                ElevatedButton.icon(
                  onPressed: () => controller.fetchStatus(),
                  icon: Obx(() => controller.isLoading.value ? SizedBox(width: 30.w, height: 30.w, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.refresh)),
                  label: Text("Check Status".tr),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF520D), foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 28.h)),
                ),
              if (approved)
                ElevatedButton(
                  onPressed: () async {
                    await clearPendingMDMobile();
                    Get.offAll(() => LoginScreen());
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 28.h)),
                  child: Text("Go to Login".tr),
                ),
              if (rejected)
                ElevatedButton(
                  onPressed: () async {
                    await clearPendingMDMobile();
                    Get.offAll(() => HospitalMDSignupScreen());
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 28.h)),
                  child: Text("Re-apply".tr),
                ),
              SizedBox(height: 20.h),
              Text("You will receive an email at your registered address after admin review.".tr, style: context.textTheme.labelMedium!.copyWith(color: Colors.grey), textAlign: TextAlign.center),
            ],
          ),
        );
      }),
      ),
    );
  }
}
