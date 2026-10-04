import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class PricingRegionAddScreen extends StatelessWidget {
  PricingRegionAddScreen({super.key});

  final controller = Get.put(PricingRegionAddController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Region", style: context.textTheme.headlineMedium!.copyWith(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 50.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("1. Find seeded region (AP + Telangana, instant)", style: context.textTheme.titleMedium),
            SizedBox(height: 20.h),
            TextField(
              controller: controller.searchController,
              onChanged: controller.onSearchChanged,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: "Nandyal, Hyderabad, Guntur...",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20.h),
            Obx(() {
              if (controller.searching.value) {
                return Center(child: Padding(padding: EdgeInsets.all(20.h), child: CircularProgressIndicator()));
              }
              return Column(
                children: controller.places.value.map((r) {
                  return Card(
                    child: ListTile(
                      leading: Icon(Icons.map, color: context.theme.colorScheme.primary),
                      title: Text(r.name),
                      subtitle: Text("${r.level.isNotEmpty ? r.level : 'area'} · ${r.cellCount} boxes"),
                      trailing: Icon(Icons.chevron_right),
                      onTap: () => controller.openPrices(r),
                    ),
                  );
                }).toList(),
              );
            }),
            SizedBox(height: 60.h),
            Divider(),
            Text("2. Circle fallback (village has no border)", style: context.textTheme.titleMedium),
            SizedBox(height: 20.h),
            CustomInputField(controller: controller.nameController, title: "Region name", placeholder: "Village name", leading: Icons.keyboard, textInputType: TextInputType.text),
            SizedBox(height: 20.h),
            CustomInputField(controller: controller.latController, title: "Lat", placeholder: "17.38", leading: Icons.map, textInputType: TextInputType.number),
            SizedBox(height: 20.h),
            CustomInputField(controller: controller.lngController, title: "Lng", placeholder: "78.48", leading: Icons.map, textInputType: TextInputType.number),
            SizedBox(height: 20.h),
            CustomInputField(controller: controller.radiusController, title: "Radius km", placeholder: "30", leading: Icons.radio_button_checked, textInputType: TextInputType.number),
            SizedBox(height: 20.h),
            OutlinedButton(onPressed: controller.handleCircleFallback, child: Text("Save circle region")),
            SizedBox(height: 30.h),
            Text("Borders: OSM contributors · DataMeet", style: context.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
