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

  void _showSortSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        color: Colors.white,
        padding: EdgeInsets.all(40.w),
        child: Obx(() => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text("Name A-Z".tr),
                  trailing: controller.sortOption.value == "name_asc" ? Icon(Icons.check, color: context.theme.colorScheme.primary) : null,
                  onTap: () {
                    controller.setSortOption("name_asc");
                    Get.back();
                  },
                ),
                ListTile(
                  title: Text("Name Z-A".tr),
                  trailing: controller.sortOption.value == "name_desc" ? Icon(Icons.check, color: context.theme.colorScheme.primary) : null,
                  onTap: () {
                    controller.setSortOption("name_desc");
                    Get.back();
                  },
                ),
                ListTile(
                  title: Text("City A-Z".tr),
                  trailing: controller.sortOption.value == "city_asc" ? Icon(Icons.check, color: context.theme.colorScheme.primary) : null,
                  onTap: () {
                    controller.setSortOption("city_asc");
                    Get.back();
                  },
                ),
                ListTile(
                  title: Text("Recently added".tr),
                  trailing: controller.sortOption.value == "recent" ? Icon(Icons.check, color: context.theme.colorScheme.primary) : null,
                  onTap: () {
                    controller.setSortOption("recent");
                    Get.back();
                  },
                ),
              ],
            )),
      ),
    );
  }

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
                    controller: controller.searchController,
                    onChanged: (val) => controller.setSearchQuery(val),
                    decoration: InputDecoration(
                      hintText: 'Search...'.tr,
                      prefixIcon: Icon(
                        Icons.search,
                        color: context.theme.colorScheme.primary,
                      ),
                      suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                controller.searchController.clear();
                                controller.setSearchQuery("");
                              },
                            )
                          : SizedBox.shrink()),
                      isCollapsed: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 20.w),
                    ),
                  ),
                ),
                SizedBox(width: 20.w),
                Obx(() => DropdownButton<String>(
                      value: controller.filterOption.value,
                      underline: const SizedBox.shrink(),
                      icon: const Icon(Icons.filter_list),
                      items: [
                        DropdownMenuItem(value: "all", child: Text("All".tr)),
                        DropdownMenuItem(value: "seeded", child: Text("Seeded".tr)),
                        DropdownMenuItem(value: "md", child: Text("MD Hospitals".tr)),
                      ],
                      onChanged: (v) => v != null ? controller.setFilterOption(v) : null,
                    )),
                SizedBox(width: 20.w),
                Obx(() => TextButton.icon(
                      onPressed: () => _showSortSheet(context),
                      icon: Icon(Icons.sort, color: controller.sortOption.value != "name_asc" ? context.theme.colorScheme.primary : null),
                      label: Text('sort'.tr),
                      style: TextButton.styleFrom(
                        foregroundColor: controller.sortOption.value != "name_asc" ? context.theme.colorScheme.primary : null,
                      ),
                    )),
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
      body: SingleChildScrollView(
        child: SlidableAutoCloseBehavior(
          child: Obx(() {
            final list = controller.filteredHospitals.value;
            if (list.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(60.w),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 80.r, color: Colors.grey[400]),
                      SizedBox(height: 20.h),
                      Text(
                        controller.hospitals.value.isEmpty ? "No hospitals found".tr : "No matching hospitals".tr,
                        style: context.textTheme.titleMedium!.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Column(
              children: list.map((h) => HospitalTile(hospital: h, handleEdit: controller.handleEdit, handleDelete: controller.handleDelete)).toList(),
            );
          }),
        ),
      ),
    );
  }
}
