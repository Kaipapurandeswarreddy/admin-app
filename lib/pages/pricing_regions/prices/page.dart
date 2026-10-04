import 'package:admin/models/pricing_region.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controller.dart';

class RegionPricesScreen extends StatelessWidget {
  RegionPricesScreen({super.key, required this.region}) : controller = Get.put(RegionPricesController(region), tag: region.id);

  final PricingRegion region;
  final RegionPricesController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Prices - ${region.name}", style: context.textTheme.headlineMedium!.copyWith(color: Colors.white))),
      body: Obx(() => ListView(
            children: controller.types.value
                .map((t) => ListTile(
                      leading: Icon(Icons.local_shipping, color: context.theme.colorScheme.primary),
                      title: Text(t.name),
                      subtitle: Text("Global: ${t.baseFare} base, ${t.driverShare}% driver"),
                      trailing: TextButton(onPressed: () => controller.handleEdit(t), child: Text("Edit".tr)),
                      onTap: () => controller.handleEdit(t),
                    ))
                .toList(),
          )),
    );
  }
}
