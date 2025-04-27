import 'dart:convert';

import 'package:admin/models/verified_driver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

import 'controller.dart';

class VerifiedDriverListScreen extends StatelessWidget {
  VerifiedDriverListScreen({super.key});

  final controller = Get.put(VerifiedDriverListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Drivers",
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(120.h),
          child: Container(
            color: context.theme.colorScheme.surface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: controller.handleAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: SlidableAutoCloseBehavior(
          child: Obx(() => Column(
                children: controller.list.value.map((d) => VerifiedDriverTile(driver: d, handleUpdate: controller.handleEdit)).toList(),
              )),
        ),
      ),
    );
  }
}

class VerifiedDriverTile extends StatelessWidget {
  const VerifiedDriverTile({super.key, required this.driver, required this.handleUpdate});

  final VerifiedDriver driver;
  final Function(VerifiedDriver) handleUpdate;

  Future<String> fetchCityName() async {
    if (driver.location == null) return "----";
    final data = await placemarkFromCoordinates(driver.location!.latitude, driver.location!.longitude);
    if (data.isNotEmpty) return data[0].locality ?? "----";
    return "----";
  }

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: const ValueKey(0),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (ctx) => handleUpdate(driver),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: "Edit",
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 60.w),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide()),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 100.h,
              backgroundImage: MemoryImage(base64Decode(driver.photo)),
            ),
            SizedBox(width: 100.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driver.name,
                  style: context.textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 10.h),
                Text(
                  driver.mobile,
                  style: context.textTheme.labelMedium,
                ),
                SizedBox(height: 20.h),
                FutureBuilder<String>(
                  initialData: "----",
                  future: fetchCityName(),
                  builder: (ctx, data) => Text(
                    data.data ?? "----",
                    style: context.textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
