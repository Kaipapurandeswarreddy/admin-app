import 'dart:convert';

import 'package:admin/models/ambulance_types.dart';
import 'package:admin/models/verified_driver.dart';
import 'package:admin/utils/requests.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller.dart';

class VerifiedDriverListScreen extends StatelessWidget {
  VerifiedDriverListScreen({super.key});

  final controller = Get.put(VerifiedDriverListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Drivers".tr,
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
                  label: Text('add'.tr),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: SlidableAutoCloseBehavior(
          child: FutureBuilder<List<AmbulanceType>>(
            future: AmbulanceType.loadFromLocal(),
            builder: (ctx, snp) {
              if (snp.hasData) {
                return Obx(
                  () => Column(
                    children: [
                      ...controller.list.value.map((d) {
                        final match = snp.data!.where((t) => t.id == d.vehicleType);
                        final vTypeName = match.isNotEmpty ? match.first.name : d.vehicleType;
                        return VerifiedDriverTile(
                          driver: d,
                          vehicleType: vTypeName,
                          handleUpdate: () => controller.handleEdit(d),
                          handleDelete: () => controller.handleDelete(d),
                          showRideHistory: () => controller.showRideHistory(d),
                        );
                      }),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 100.w),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: controller.skip.value == 0 ? null : () => controller.skip.value -= 10,
                              icon: Icon(Icons.keyboard_double_arrow_left),
                            ),
                            Spacer(),
                            Text(
                              "${controller.skip.value + 1} - ${controller.skip.value + 10} of ${controller.total.value}",
                              style: context.textTheme.titleMedium,
                            ),
                            Spacer(),
                            IconButton(
                              onPressed: controller.skip.value + 10 > controller.total.value ? null : () => controller.skip.value += 10,
                              icon: Icon(Icons.keyboard_double_arrow_right),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 100.h),
                child: const Center(child: CircularProgressIndicator()),
              );
            },
          ),
        ),
      ),
    );
  }
}

class VerifiedDriverTile extends StatelessWidget {
  const VerifiedDriverTile({super.key, required this.driver, required this.handleUpdate, required this.vehicleType, required this.handleDelete, required this.showRideHistory});

  final VerifiedDriver driver;
  final String vehicleType;
  final Function handleUpdate;
  final Function handleDelete;
  final Function showRideHistory;

  Future<String> fetchCityName() async {
    if (driver.location == null) return "----";
    final data = await placemarkFromCoordinates(driver.location!.latitude, driver.location!.longitude);
    if (data.isNotEmpty) return data[0].locality ?? "----";
    return "----";
  }

  Future<String> _resolvePhotoUrl(String photoUrl) async {
    if (photoUrl.isEmpty) return "";
    String url = photoUrl;
    if (url.contains("storage.googleapis.com/ambigo-driver-docs/")) {
      final idx = url.indexOf("ambigo-driver-docs/");
      final objectPath = url.substring(idx + "ambigo-driver-docs/".length);
      url = "$domain/api/v2/media/view?path=$objectPath";
    }
    if (url.startsWith("http://") || url.startsWith("https://") || url.startsWith("/")) {
      if (url.startsWith("/")) {
        url = "$domain$url";
      }
      if (url.contains("/api/v2/media/view")) {
        if (!url.contains("api_key=")) {
          url += (url.contains("?") ? "&" : "?") + "api_key=$apiKey";
        }
        if (!url.contains("token=")) {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString("access_token");
          if (token != null && token.isNotEmpty) {
            url += "&token=${Uri.encodeComponent(token)}";
          }
        }
      }
      return url;
    }
    return photoUrl;
  }

  Widget _buildDriverAvatar(String photoUrl) {
    if (photoUrl.isEmpty) {
      return CircleAvatar(
        radius: 100.h,
        child: const Icon(Icons.person),
      );
    }

    // Base64 string fallback
    if (!photoUrl.startsWith("http") && !photoUrl.startsWith("/") && !photoUrl.contains("storage.googleapis.com")) {
      try {
        return CircleAvatar(
          radius: 100.h,
          backgroundImage: MemoryImage(base64Decode(photoUrl)),
        );
      } catch (_) {}
    }

    return FutureBuilder<String>(
      future: _resolvePhotoUrl(photoUrl),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          return CircleAvatar(
            radius: 100.h,
            backgroundImage: NetworkImage(snapshot.data!),
            backgroundColor: Colors.grey.shade200,
          );
        }
        return CircleAvatar(
          radius: 100.h,
          backgroundColor: Colors.grey.shade200,
          child: const Icon(Icons.person),
        );
      },
    );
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
          SlidableAction(
            onPressed: (ctx) => handleUpdate(),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: "Edit",
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (ctx) => handleDelete(),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.cancel_outlined,
            label: "Ban",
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
            _buildDriverAvatar(driver.photo),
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
                SizedBox(height: 10.h),
                Text(
                  vehicleType.tr,
                  style: context.textTheme.titleMedium,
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
          ],
        ),
      ),
    );
  }
}
