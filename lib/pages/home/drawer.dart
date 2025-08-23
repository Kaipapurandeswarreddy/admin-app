import 'package:admin/models/ride.dart';
import 'package:admin/pages/ambulance/list/page.dart';
import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/pages/driver/unverified/list/page.dart';
import 'package:admin/pages/driver/unverified/listAll.dart';
import 'package:admin/pages/driver/verified/list/page.dart';
import 'package:admin/pages/hospitals/list/page.dart';
import 'package:admin/pages/rides/list/page.dart';
import 'package:admin/pages/user/list/page.dart';
import 'package:admin/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomDrawer extends StatelessWidget {
  CustomDrawer({super.key});

  final controller = Get.put(CustomDrawerController());

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: context.theme.colorScheme.onPrimary,
      width: MediaQuery.of(context).size.width * 2 / 3,
      child: ListView(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            decoration: BoxDecoration(
              color: context.theme.colorScheme.primary,
            ),
            child: Image.asset(
              "assets/ambigo/logo_nobg.PNG",
            ),
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.location_city),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Hospitals",
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => HospitalListScreen()),
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.location_city),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Ambulances",
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => AmbulanceListScreen()),
          ),
          Obx(() => ExpansionTile(
                initiallyExpanded: controller.unvrfDriverUpdates.value,
                collapsedBackgroundColor: context.theme.colorScheme.surface,
                iconColor: context.theme.colorScheme.primary,
                collapsedIconColor: context.theme.colorScheme.primary,
                leading: Icon(Icons.people),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text(
                    "Drivers",
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium!.copyWith(
                      color: context.theme.colorScheme.primary,
                    ),
                  ),
                ),
                children: [
                  ListTile(
                    tileColor: context.theme.colorScheme.tertiary,
                    textColor: context.theme.colorScheme.onTertiary,
                    iconColor: context.theme.colorScheme.onTertiary,
                    titleTextStyle: context.textTheme.titleMedium,
                    title: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 50.w),
                      child: Text("Verified"),
                    ),
                    onTap: () => Get.to(() => VerifiedDriverListScreen()),
                  ),
                  ListTile(
                    tileColor: context.theme.colorScheme.tertiary,
                    textColor: context.theme.colorScheme.onTertiary,
                    iconColor: context.theme.colorScheme.onTertiary,
                    titleTextStyle: context.textTheme.titleMedium,
                    trailing: controller.unvrfDriverUpdates.value ? Icon(Icons.notification_important) : null,
                    title: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 50.w),
                      child: Text("Pending"),
                    ),
                    onTap: () => Get.to(() => UnvrfDriverListScreen()),
                  ),
                  ListTile(
                    tileColor: context.theme.colorScheme.tertiary,
                    textColor: context.theme.colorScheme.onTertiary,
                    iconColor: context.theme.colorScheme.onTertiary,
                    titleTextStyle: context.textTheme.titleMedium,
                    title: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 50.w),
                      child: Text("Unverified"),
                    ),
                    onTap: () => Get.to(() => ListAllUnvrfDriversScreen()),
                  ),
                ],
              )),
          ExpansionTile(
            collapsedBackgroundColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            collapsedIconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.drive_eta),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Rides",
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            children: [
              ListTile(
                tileColor: context.theme.colorScheme.tertiary,
                textColor: context.theme.colorScheme.onTertiary,
                iconColor: context.theme.colorScheme.onTertiary,
                titleTextStyle: context.textTheme.titleMedium,
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 50.w),
                  child: Text("Completed"),
                ),
                onTap: () async {
                  try {
                    Get.context!.loaderOverlay.show();
                    final response = await httpPostRequest(route: "/api/admin/rides/completed/list", body: {});
                    final rides = List.from(response).map((j) => Ride.fromJSON(j)).toList();
                    Get.to(() => RidesListScreen(title: "Completed Rides", rides: rides));
                  } on HTTPException catch (e) {
                    Fluttertoast.showToast(msg: e.detail);
                  } catch (e) {
                    safePrint(e);
                    Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
                  } finally {
                    Get.context?.loaderOverlay.hide();
                  }
                },
              ),
              ListTile(
                tileColor: context.theme.colorScheme.tertiary,
                textColor: context.theme.colorScheme.onTertiary,
                iconColor: context.theme.colorScheme.onTertiary,
                titleTextStyle: context.textTheme.titleMedium,
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 50.w),
                  child: Text("Ongoing"),
                ),
                onTap: () async {
                  try {
                    Get.context!.loaderOverlay.show();
                    final response = await httpPostRequest(route: "/api/admin/rides/ongoing/list", body: {});
                    final rides = List.from(response).map((j) => Ride.fromJSON(j)).toList();
                    Get.to(() => RidesListScreen(title: "Ongoing Rides", rides: rides));
                  } on HTTPException catch (e) {
                    Fluttertoast.showToast(msg: e.detail);
                  } catch (e) {
                    safePrint(e);
                    Fluttertoast.showToast(msg: "Unexpected error occurred, please try again!");
                  } finally {
                    Get.context?.loaderOverlay.hide();
                  }
                },
              ),
            ],
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.emoji_people),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Users",
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => UserListScreen()),
          ),
          ListTile(
            tileColor: context.theme.colorScheme.primary,
            iconColor: context.theme.colorScheme.surface,
            titleTextStyle: context.textTheme.titleMedium,
            leading: Icon(Icons.logout),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Logout",
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.surface,
                ),
              ),
            ),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove("token");
              Get.offAll(() => LoginScreen());
            },
          ),
        ],
      ),
    );
  }
}

class CustomDrawerController extends GetxController {
  final unvrfDriverUpdates = false.obs;

  @override
  void onInit() {
    super.onInit();
    httpPostRequest(route: "/api/admin/driver/unverified/updates/counter", body: {}).then((response) async {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString("unvrf_driver_counter") != response) unvrfDriverUpdates.value = true;
    }).catchError((error) {});
  }
}
