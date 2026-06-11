import 'package:admin/models/unverified_driver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

import 'controller.dart';

class UnvrfDriverListScreen extends StatelessWidget {
  UnvrfDriverListScreen({super.key});

  final controller = Get.put(UnvrfDriverListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Pending Drivers".tr,
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Obx(() => Column(
                children: controller.list.value.map((d) => UnvrfDriverTile(driver: d, handleClick: controller.goToDetailsScreen)).toList(),
              )),
        ),
      ),
    );
  }
}

class UnvrfDriverTile extends StatelessWidget {
  const UnvrfDriverTile({super.key, required this.driver, required this.handleClick});

  final UnverifiedDriver driver;
  final Function(String) handleClick;

  Future<String> fetchCityName() async {
    if (driver.location == null) return "----";
    final data = await placemarkFromCoordinates(driver.location!.latitude, driver.location!.longitude);
    if (data.isNotEmpty) return data[0].locality ?? "----";
    return "----";
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => handleClick(driver.id),
      child: Ink(
        padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 60.w),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide()),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    driver.name,
                    style: context.textTheme.titleMedium,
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
                      data.data?.tr ?? "----",
                      style: context.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.forward, size: 60.h),
          ],
        ),
      ),
    );
  }
}
