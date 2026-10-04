import 'package:admin/widgets/inputField.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'controller.dart';

class MDAmbulanceListScreen extends StatelessWidget {
  MDAmbulanceListScreen({super.key});
  final controller = Get.put(MDAmbulanceListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ambulances".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context),
        child: Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.ambulances.value.isEmpty) {
          return Center(child: Text("No ambulances yet — tap + to add".tr, style: context.textTheme.titleMedium));
        }
        return ListView.separated(
          padding: EdgeInsets.all(30.w),
          itemCount: controller.ambulances.value.length,
          separatorBuilder: (_, __) => SizedBox(height: 20.h),
          itemBuilder: (context, i) {
            final ambulance = controller.ambulances.value[i];
            final isOpen = controller.expanded.value.contains(ambulance.id);
            final activeDriver = ambulance.drivers.where((d) => d.active).toList();
            return Card(
              child: ExpansionTile(
                key: Key(ambulance.id),
                initiallyExpanded: isOpen,
                onExpansionChanged: (_) => controller.toggleExpanded(ambulance.id),
                leading: CircleAvatar(child: Icon(Icons.local_shipping)),
                title: Text(ambulance.label, style: context.textTheme.titleMedium),
                subtitle: Text(
                  activeDriver.isEmpty ? "No active driver" : "Active: ${activeDriver.first.mobile}",
                  style: context.textTheme.labelSmall,
                ),
                children: [
                  ...ambulance.drivers.map((d) => SwitchListTile(
                        title: Text(d.mobile, style: context.textTheme.titleSmall),
                        subtitle: Text(d.active ? "Active — can login" : "Inactive — login blocked",
                            style: TextStyle(color: d.active ? Colors.green : Colors.grey)),
                        value: d.active,
                        onChanged: (v) => controller.handleToggleNumber(ambulance, d, v),
                      )),
                  Padding(
                    padding: EdgeInsets.fromLTRB(30.w, 0, 30.w, 20.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomInputField(
                            controller: controller.mobileControllerFor(ambulance.id),
                            title: "Driver mobile".tr,
                            placeholder: "10-digit mobile",
                            leading: Icons.phone,
                            textInputType: TextInputType.phone,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        IconButton.filled(
                          icon: Icon(Icons.person_add),
                          tooltip: "Add number",
                          onPressed: () => controller.handleAddNumber(ambulance),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  void _showCreateDialog(BuildContext context) {
    controller.labelController.clear();
    Get.dialog(
      AlertDialog(
        title: Text("Add Ambulance".tr),
        content: CustomInputField(
          controller: controller.labelController,
          title: "Label".tr,
          placeholder: "Ambulance-1",
          leading: Icons.local_shipping,
          textInputType: TextInputType.text,
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text("Cancel".tr)),
          ElevatedButton(onPressed: controller.handleCreateAmbulance, child: Text("Add".tr)),
        ],
      ),
    );
  }
}
