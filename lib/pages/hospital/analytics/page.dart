import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class HospitalAnalyticsController extends GetxController {
  final range = "7d".obs;
  final analytics = Rx<Map<String, dynamic>?>(null);
  final isLoading = false.obs;

  Future<void> loadAnalytics() async {
    isLoading.value = true;
    try {
      final res = await httpPostRequest(route: "/api/v2/hospital/analytics", body: {"range": range.value});
      analytics.value = Map<String, dynamic>.from(res);
    } catch (e) {
      safePrint(e);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadAnalytics();
    ever(range, (_) => loadAnalytics());
  }
}

class HospitalAnalyticsScreen extends StatelessWidget {
  HospitalAnalyticsScreen({super.key});
  final controller = Get.put(HospitalAnalyticsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Analytics".tr, style: context.textTheme.headlineMedium!.copyWith(color: Colors.white))),
      body: Obx(() {
        if (controller.isLoading.value) return Center(child: CircularProgressIndicator());
        final data = controller.analytics.value;
        if (data == null) return Center(child: Text("No data".tr));
        final byCondition = Map<String, dynamic>.from(data["byCondition"] ?? {});
        final byAmbulance = Map<String, dynamic>.from(data["byAmbulanceType"] ?? {});
        final total = data["total"] ?? 0;
        return SingleChildScrollView(
          padding: EdgeInsets.all(40.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _rangeChip("7d", "7 days"),
                  SizedBox(width: 20.w),
                  _rangeChip("30d", "30 days"),
                  Spacer(),
                  Text("Total: $total", style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: 40.h),
              Text("By Condition", style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
              SizedBox(height: 20.h),
              ...byCondition.entries.map((e) => Card(child: ListTile(title: Text(e.key), trailing: Text("${e.value}")))),
              SizedBox(height: 40.h),
              Text("By Ambulance Type", style: context.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
              SizedBox(height: 20.h),
              ...byAmbulance.entries.map((e) => Card(child: ListTile(title: Text(e.key.isEmpty ? "Unknown" : e.key), trailing: Text("${e.value}")))),
            ],
          ),
        );
      }),
    );
  }

  Widget _rangeChip(String val, String label) {
    return Obx(() => ChoiceChip(
          label: Text(label),
          selected: controller.range.value == val,
          onSelected: (_) => controller.range.value = val,
        ));
  }
}
