import 'package:admin/models/unverified_driver.dart';
import 'package:admin/pages/driver/unverified/detail/page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:admin/utils/utils.dart';

class ListAllUnvrfDriversScreen extends StatelessWidget {
  ListAllUnvrfDriversScreen({super.key});

  final controller = Get.put(ListAllUnvrfController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Unverified Drivers".tr,
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Obx(() => Column(
              children: controller.list.value.map((d) => UnvrfDriverTile(driver: d, handleClick: controller.goToDetailsScreen)).toList(),
            )),
      ),
    );
  }
}

class ListAllUnvrfController extends GetxController {
  final list = Rx<List<UnverifiedDriver>>([]);

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(route: "/api/v2/admin/drivers/unverified/list/all", body: {});
      final temp = List.from(response).map((j) => UnverifiedDriver.fromJSON(j)).toList();
      list.value = temp;
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      safePrint("Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }

  Future<void> goToDetailsScreen(String id) async {
    try {
      Get.context!.loaderOverlay.show();
      final response = await httpPostRequest(
        route: "/api/v2/admin/drivers/unverified/fetch",
        body: {"id": id},
      );
      final temp = UnverifiedDriver.fromJSON(response);
      Get.context!.loaderOverlay.hide();

      await Get.to(() => UnvrfDriverDetailsScreen(driver: temp));
      await loadData();
    } on HTTPException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (e) {
      safePrint(e);
      Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
    } finally {
      Get.context!.loaderOverlay.hide();
    }
  }
}

class UnvrfDriverTile extends StatelessWidget {
  const UnvrfDriverTile({super.key, required this.driver, required this.handleClick});

  final UnverifiedDriver driver;
  final Function(String) handleClick;

  Future<String> fetchCityName() async {
    if (driver.location == null) return "----";
    final data = await placemarkFromCoordinates(driver.location!.latitude, driver.location!.longitude);
    if (data.isNotEmpty) return data[0].locality ?? "----";
    return "----";
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => handleClick(driver.id),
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
                  driver.name,
                  style: context.textTheme.titleMedium,
                ),
                SizedBox(height: 10.h),
                Text(
                  driver.mobile,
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
          if (driver.underProgress)
            Column(
              children: [
                Icon(Icons.timelapse, size: 50.sp),
                SizedBox(height: 10.h),
                Text(
                  "Under\nVerification".tr,
                  style: context.textTheme.titleMedium?.copyWith(fontSize: 25.sp),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
        ],
      ),
      ),
    );
  }
}
