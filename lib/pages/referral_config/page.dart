import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'controller.dart';

class ReferralConfigScreen extends StatelessWidget {
  ReferralConfigScreen({super.key});

  final controller = Get.put(ReferralConfigController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text("Referral Configuration", style: TextStyle(fontSize: 60.sp)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: Icon(Icons.save, color: Colors.blue.shade700),
            onPressed: controller.saveConfig,
          ),
          SizedBox(width: 20.w),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          padding: EdgeInsets.all(40.w),
          itemCount: controller.configs.length,
          itemBuilder: (context, index) {
            final config = controller.configs[index];
            return Container(
              margin: EdgeInsets.only(bottom: 50.h),
              padding: EdgeInsets.all(50.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30.r),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        config.type.replaceAll("_", " ").capitalizeFirst ?? config.type,
                        style: TextStyle(fontSize: 50.sp, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
                      ),
                      Switch(
                        value: config.enabled,
                        onChanged: (val) {
                          config.enabled = val;
                          controller.configs.refresh();
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 40.h),
                  _buildNumberField("Referrer Amount (₹)", config.referrerAmount.toStringAsFixed(0), (val) {
                    config.referrerAmount = double.tryParse(val) ?? 0;
                  }),
                  SizedBox(height: 30.h),
                  _buildNumberField("New User/Driver Amount (₹)", config.newUserAmount.toStringAsFixed(0), (val) {
                    config.newUserAmount = double.tryParse(val) ?? 0;
                  }),
                  SizedBox(height: 30.h),
                  _buildNumberField("Rides Required for Credit", config.ridesRequired.toString(), (val) {
                    config.ridesRequired = int.tryParse(val) ?? 0;
                  }),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildNumberField(String label, String initialValue, Function(String) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 40.sp, color: Colors.black87)),
        SizedBox(height: 10.h),
        TextFormField(
          initialValue: initialValue,
          keyboardType: TextInputType.number,
          style: TextStyle(fontSize: 45.sp),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20.r)),
            contentPadding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 30.h),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
