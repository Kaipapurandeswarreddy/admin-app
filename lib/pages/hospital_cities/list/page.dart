import 'package:admin/pages/hospital_cities/add/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';

import 'controller.dart';
import 'tile.dart';

class HospitalCityListScreen extends StatelessWidget {
  HospitalCityListScreen({super.key});

  final controller = Get.put(HospitalCityListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Service Areas",
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(120.h),
          child: Container(
            color: context.theme.colorScheme.surface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(child: SizedBox()),
                SizedBox(width: 20.w),
                TextButton.icon(
                  onPressed: controller.handleSync,
                  icon: const Icon(Icons.sync),
                  label: Text('Sync Now'),
                ),
                SizedBox(width: 20.w),
                TextButton.icon(
                  onPressed: () async {
                    await Get.to(() => HospitalCityAddScreen());
                    await controller.loadCities();
                  },
                  icon: const Icon(Icons.add),
                  label: Text('Add'),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SlidableAutoCloseBehavior(
        child: Obx(() => controller.cities.value.isEmpty
            ? Center(child: Text("No service areas yet. Add one to start seeding hospitals.", style: context.textTheme.titleMedium))
            : ListView(
                children: controller.cities.value.map((c) => HospitalCityTile(city: c, handleEdit: controller.handleEdit, handleDelete: controller.handleDelete)).toList(),
              )),
      ),
    );
  }
}
