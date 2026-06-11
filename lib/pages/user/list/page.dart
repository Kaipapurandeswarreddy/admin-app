import 'package:admin/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

import 'controller.dart';

class UserListScreen extends StatelessWidget {
  UserListScreen({super.key});

  final controller = Get.put(UserListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Users".tr,
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Obx(() => SlidableAutoCloseBehavior(
                child: Column(
                  children: controller.list.value
                      .map((u) => UserTile(
                            user: u,
                            showRideHistory: () => controller.showRideHistory(u),
                          ))
                      .toList(),
                ),
              )),
        ),
      ),
    );
  }
}

class UserTile extends StatelessWidget {
  const UserTile({super.key, required this.user, required this.showRideHistory});

  final User user;
  final Function showRideHistory;

  Future<String> fetchCityName() async {
    if (user.location == null) return "----";
    final data = await placemarkFromCoordinates(user.location!.latitude, user.location!.longitude);
    if (data.isNotEmpty) return data[0].locality ?? "----";
    return "----";
  }

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: const ValueKey(0),
      startActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (ctx) => showRideHistory(),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.directions_car,
            label: "Rides".tr,
          ),
        ],
      ),
      child: Container(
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
                    user.name,
                    style: context.textTheme.titleMedium,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    user.mobile,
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
