import 'package:admin/pages/hospitals/add/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';

import 'controller.dart';
import 'hospitalTile.dart';

class HospitalListScreen extends StatelessWidget {
  HospitalListScreen({super.key});

  final controller = Get.put(HospitalListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Hospitals".tr,
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(120.h),
          child: Container(
            color: context.theme.colorScheme.surface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search...'.tr,
                      prefixIcon: Icon(
                        Icons.search,
                        color: context.theme.colorScheme.primary,
                      ),
                      isCollapsed: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 20.w),
                    ),
                  ),
                ),
                SizedBox(width: 20.w),
                TextButton.icon(
                  onPressed: () {
                    // Sort action
                  },
                  icon: const Icon(Icons.sort),
                  label: Text('sort'.tr),
                ),
                SizedBox(width: 20.w),
                TextButton.icon(
                  onPressed: () async {
                    await Get.to(() => HospitalAddScreen());
                    await controller.loadHospitals();
                  },
                  icon: const Icon(Icons.add),
                  label: Text('add'.tr),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: SlidableAutoCloseBehavior(
            child: Obx(() => Column(
                  children: controller.hospitals.value.map((h) => HospitalTile(hospital: h, handleEdit: controller.handleEdit, handleDelete: controller.handleDelete)).toList(),
                )),
          ),
        ),
      ),
    );
  }
}
