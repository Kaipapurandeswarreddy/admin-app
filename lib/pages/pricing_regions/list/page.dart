import 'package:admin/pages/pricing_regions/list/tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';

import 'controller.dart';

class PricingRegionListScreen extends StatelessWidget {
  PricingRegionListScreen({super.key});

  final controller = Get.put(PricingRegionListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Pricing Regions",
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
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Text(
                      "Pickup decides price. No match = global price.",
                      style: context.textTheme.bodyMedium,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: controller.handleAdd,
                  icon: const Icon(Icons.add),
                  label: Text('Add'),
                ),
                SizedBox(width: 20.w),
              ],
            ),
          ),
        ),
      ),
      body: SlidableAutoCloseBehavior(
        child: Obx(() => controller.regions.value.isEmpty
            ? Center(child: Text("No regions yet. Add Hyderabad from OSM to start.", style: context.textTheme.titleMedium))
            : ListView(
                children: controller.regions.value
                    .map((r) => PricingRegionTile(
                          region: r,
                          onPrices: () => controller.handlePrices(r),
                          onRefresh: () => controller.handleRefresh(r),
                          onDelete: () => controller.handleDelete(r),
                        ))
                    .toList(),
              )),
      ),
    );
  }
}
