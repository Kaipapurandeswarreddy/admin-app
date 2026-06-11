import 'dart:convert';

import 'package:admin/models/ambulance_types.dart';
import 'package:admin/pages/ambulance/add/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';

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
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: SlidableAutoCloseBehavior(
            child: Obx(() => Column(
                  children: controller.ambulanceList.value.map((a) => AmbulanceTile(ambulance: a, handleEdit: controller.handleUpdate)).toList(),
                )),
          ),
        ),
      ),
    );
  }
}

class AmbulanceTile extends StatelessWidget {
  const AmbulanceTile({super.key, required this.ambulance, required this.handleEdit});

  final AmbulanceType ambulance;
  // final Function(AmbulanceType) handleDelete;
  final Function(AmbulanceType) handleEdit;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: const ValueKey(0),
      // startActionPane: ActionPane(
      //   motion: const ScrollMotion(),
      //   children: [
      //     SlidableAction(
      //       onPressed: (ctx) => handleDelete(ambulance),
      //       backgroundColor: Colors.red,
      //       foregroundColor: Colors.white,
      //       icon: Icons.delete,
      //       label: "Delete",
      //     ),
      //   ],
      // ),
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
            CircleAvatar(
              radius: 100.h,
              backgroundImage: MemoryImage(base64Decode(ambulance.photo)),
            ),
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
