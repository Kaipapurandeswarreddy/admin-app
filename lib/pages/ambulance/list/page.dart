import 'dart:convert';

import 'package:admin/models/ambulance_types.dart';
import 'package:admin/pages/ambulance/add/page.dart';
import 'package:admin/utils/requests.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller.dart';

class AmbulanceListScreen extends StatelessWidget {
  AmbulanceListScreen({super.key});

  final controller = Get.put(AmbulanceListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Ambulance Types".tr,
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
                  onPressed: () async {
                    await Get.to(() => AmbulanceAddScreen());
                    await controller.loadAmbulances();
                  },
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
          child:           Obx(() => Column(
                children: controller.ambulanceList.value.map((a) => AmbulanceTile(ambulance: a, handleEdit: controller.handleUpdate, handleDelete: controller.handleDelete)).toList(),
              )),
        ),
      ),
    );
  }
}

class AmbulanceTile extends StatelessWidget {
  const AmbulanceTile({super.key, required this.ambulance, required this.handleEdit, required this.handleDelete});

  final AmbulanceType ambulance;
  final Function(AmbulanceType) handleDelete;
  final Function(AmbulanceType) handleEdit;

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

  Widget _buildAmbulanceAvatar(String photoUrl) {
    if (photoUrl.isEmpty) {
      return CircleAvatar(
        radius: 100.h,
        child: const Icon(Icons.local_hospital),
      );
    }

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
          child: const Icon(Icons.local_hospital),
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
            onPressed: (ctx) => handleDelete(ambulance),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: "Delete",
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (ctx) => handleEdit(ambulance),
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
            _buildAmbulanceAvatar(ambulance.photo),
            SizedBox(width: 100.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ambulance.name.tr,
                  style: context.textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 30.h),
                Text(
                  "ID: ${ambulance.id}",
                  style: context.textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
