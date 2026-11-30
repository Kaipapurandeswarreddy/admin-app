import 'dart:convert';

import 'package:admin/models/ride.dart';
import 'package:admin/pages/ambulance/list/page.dart';
import 'package:admin/pages/auth/login/page.dart';
import 'package:admin/pages/driver/unverified/list/page.dart';
import 'package:admin/pages/driver/unverified/listAll.dart';
import 'package:admin/pages/driver/verified/list/page.dart';
import 'package:admin/pages/feedback/list/page.dart';
import 'package:admin/pages/hospital/ambulances/list/page.dart';
import 'package:admin/pages/hospital/analytics/page.dart';
import 'package:admin/pages/hospital/dashboard/page.dart';
import 'package:admin/pages/hospital/profile/page.dart';
import 'package:admin/pages/hospital/receptionists/list/page.dart';
import 'package:admin/pages/hospital/rides/page.dart';
import 'package:admin/pages/hospital_cities/list/page.dart';
import 'package:admin/pages/hospital_mds/list/page.dart';
import 'package:admin/pages/hospital_pending/list/page.dart';
import 'package:admin/pages/pricing_regions/list/page.dart';
import 'package:admin/pages/surcharge_settings/page.dart';
import 'package:admin/pages/hospitals/list/page.dart';
import 'package:admin/pages/referral_config/page.dart';
import 'package:admin/pages/rides/list/page.dart';
import 'package:admin/pages/user/list/page.dart';
import 'package:admin/utils/accountDeletion.dart';
import 'package:admin/utils/authToken.dart';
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
      child: Obx(() {
        final isMD = controller.isHospitalMD.value;
        if (isMD) {
          return ListView(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            children: [
              DrawerHeader(
                margin: EdgeInsets.zero,
                decoration: BoxDecoration(color: context.theme.colorScheme.primary),
                child: Image.asset("assets/ambigo/logo_nobg.PNG"),
              ),
              ListTile(
                tileColor: context.theme.colorScheme.surface,
                iconColor: context.theme.colorScheme.primary,
                leading: Icon(Icons.dashboard),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text("Dashboard".tr, overflow: TextOverflow.ellipsis, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.primary)),
                ),
                onTap: () => Get.to(() => HospitalDashboardScreen()),
              ),
              ListTile(
                tileColor: context.theme.colorScheme.surface,
                iconColor: context.theme.colorScheme.primary,
                leading: Icon(Icons.badge_outlined),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text("Staff & Roles".tr, overflow: TextOverflow.ellipsis, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.primary)),
                ),
                onTap: () => Get.to(() => HospitalReceptionistListScreen()),
              ),
              ListTile(
                tileColor: context.theme.colorScheme.surface,
                iconColor: context.theme.colorScheme.primary,
                leading: Icon(Icons.local_shipping),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text("Ambulances".tr, overflow: TextOverflow.ellipsis, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.primary)),
                ),
                onTap: () => Get.to(() => MDAmbulanceListScreen()),
              ),
              ListTile(
                tileColor: context.theme.colorScheme.surface,
                iconColor: context.theme.colorScheme.primary,
                leading: Icon(Icons.local_hospital),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text("My Hospital".tr, overflow: TextOverflow.ellipsis, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.primary)),
                ),
                onTap: () => Get.to(() => HospitalProfileScreen()),
              ),
              ListTile(
                tileColor: context.theme.colorScheme.surface,
                iconColor: context.theme.colorScheme.primary,
                leading: Icon(Icons.drive_eta),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text("Rides".tr, overflow: TextOverflow.ellipsis, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.primary)),
                ),
                onTap: () => Get.to(() => HospitalRidesScreen()),
              ),
              ListTile(
                tileColor: context.theme.colorScheme.surface,
                iconColor: context.theme.colorScheme.primary,
                leading: Icon(Icons.analytics),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text("Analytics".tr, overflow: TextOverflow.ellipsis, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.primary)),
                ),
                onTap: () => Get.to(() => HospitalAnalyticsScreen()),
              ),
              ListTile(
                tileColor: context.theme.colorScheme.surface,
                iconColor: context.theme.colorScheme.primary,
                leading: Icon(Icons.language),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text("language".tr, overflow: TextOverflow.ellipsis, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.primary)),
                ),
                onTap: () {
                  Get.bottomSheet(
                    Container(
                      color: Colors.white,
                      padding: EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('select_language'.tr.tr, style: context.textTheme.titleLarge),
                          SizedBox(height: 20),
                          ListTile(title: Text('english'.tr.tr), onTap: () { Get.updateLocale(const Locale('en', 'US')); Get.back(); }),
                          ListTile(title: Text('hindi'.tr.tr), onTap: () { Get.updateLocale(const Locale('hi', 'IN')); Get.back(); }),
                          ListTile(title: Text('telugu'.tr.tr), onTap: () { Get.updateLocale(const Locale('te', 'IN')); Get.back(); }),
                          ListTile(title: Text('kannada'.tr.tr), onTap: () { Get.updateLocale(const Locale('kn', 'IN')); Get.back(); }),
                        ],
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                tileColor: context.theme.colorScheme.surface,
                iconColor: const Color(0xFFDC2626),
                leading: const Icon(Icons.delete_forever_outlined),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text(
                    "Delete Account".tr,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium!.copyWith(color: const Color(0xFFDC2626)),
                  ),
                ),
                onTap: () => startAdminAccountDeletionFlow(context),
              ),
              ListTile(
                tileColor: context.theme.colorScheme.primary,
                iconColor: context.theme.colorScheme.surface,
                titleTextStyle: context.textTheme.titleMedium,
                leading: Icon(Icons.logout),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text("Logout".tr, overflow: TextOverflow.ellipsis, style: context.textTheme.titleMedium!.copyWith(color: context.theme.colorScheme.surface)),
                ),
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  try {
                    final token = prefs.getString("access_token");
                    if (token != null) {
                      await httpPostRequest(route: "/api/v2/auth/logout", body: {});
                    }
                  } catch (_) {}
                  await prefs.remove("access_token");
                  await prefs.remove("refresh_token");
                  resetAuthTokenCache();
                  Get.deleteAll(force: true);
                  Get.offAll(() => LoginScreen());
                },
              ),
            ],
          );
        }
        return ListView(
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
                  "Hospitals".tr,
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
            leading: Icon(Icons.map),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Service Areas".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => HospitalCityListScreen()),
          ),
          Obx(() => ListTile(
                tileColor: context.theme.colorScheme.surface,
                iconColor: context.theme.colorScheme.primary,
                leading: Icon(Icons.pending_actions),
                trailing: controller.pendingHospUpdates.value ? Icon(Icons.notification_important, color: Colors.red) : null,
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Text(
                    "Pending Hospitals".tr,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium!.copyWith(
                      color: context.theme.colorScheme.primary,
                    ),
                  ),
                ),
                onTap: () => Get.to(() => PendingHospitalListScreen()),
              )),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.admin_panel_settings),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "MD Logins".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => HospitalMDListScreen()),
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.location_city),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Ambulances".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => AmbulanceListScreen()),
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.map),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Pricing Regions".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => PricingRegionListScreen()),
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.percent),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Surcharges".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => SurchargeSettingsScreen()),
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
                    "Drivers".tr,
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
                      child: Text("verified".tr),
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
                      child: Text("pending".tr),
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
                      child: Text("unverified".tr),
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
                "Rides".tr,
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
                  child: Text("completed".tr),
                ),
                onTap: () async {
                  try {
                    Get.context!.loaderOverlay.show();
                    final response = await httpPostRequest(route: "/api/v2/admin/rides/completed/list", body: {});
                    final rides = List.from(response).map((j) => Ride.fromJSON(j)).toList();
                    Get.to(() => RidesListScreen(title: "Completed Rides".tr, rides: rides));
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
                  child: Text("ongoing".tr),
                ),
                onTap: () async {
                  try {
                    Get.context!.loaderOverlay.show();
                    final response = await httpPostRequest(route: "/api/v2/admin/rides/ongoing/list", body: {});
                    final rides = List.from(response).map((j) => Ride.fromJSON(j)).toList();
                    Get.to(() => RidesListScreen(title: "Ongoing Rides".tr, rides: rides));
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
                "Users".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => UserListScreen()),
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.settings),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Referral Config".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () {
              Get.back();
              Get.to(() => ReferralConfigScreen());
            },
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.feedback),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Feedback".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () => Get.to(() => FeedbackAdminScreen()),
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: context.theme.colorScheme.primary,
            leading: Icon(Icons.language),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "language".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.primary,
                ),
              ),
            ),
            onTap: () {
              Get.bottomSheet(
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('select_language'.tr.tr, style: context.textTheme.titleLarge),
                      SizedBox(height: 20),
                      ListTile(title: Text('english'.tr.tr), onTap: () { Get.updateLocale(const Locale('en', 'US')); Get.back(); }),
                      ListTile(title: Text('hindi'.tr.tr), onTap: () { Get.updateLocale(const Locale('hi', 'IN')); Get.back(); }),
                      ListTile(title: Text('telugu'.tr.tr), onTap: () { Get.updateLocale(const Locale('te', 'IN')); Get.back(); }),
                      ListTile(title: Text('kannada'.tr.tr), onTap: () { Get.updateLocale(const Locale('kn', 'IN')); Get.back(); }),
                    ],
                  ),
                ),
              );
            },
          ),
          ListTile(
            tileColor: context.theme.colorScheme.surface,
            iconColor: const Color(0xFFDC2626),
            titleTextStyle: context.textTheme.titleMedium,
            leading: const Icon(Icons.delete_forever_outlined),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Delete Account".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(color: const Color(0xFFDC2626)),
              ),
            ),
            onTap: () => startAdminAccountDeletionFlow(context),
          ),
          ListTile(
            tileColor: context.theme.colorScheme.primary,
            iconColor: context.theme.colorScheme.surface,
            titleTextStyle: context.textTheme.titleMedium,
            leading: Icon(Icons.logout),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                "Logout".tr,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium!.copyWith(
                  color: context.theme.colorScheme.surface,
                ),
              ),
            ),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              try {
                final token = prefs.getString("access_token");
                if (token != null) {
                  await httpPostRequest(
                    route: "/api/v2/auth/logout",
                    body: {},
                  );
                }
              } catch (_) {}
              await prefs.remove("access_token");
              await prefs.remove("refresh_token");
              resetAuthTokenCache();
              Get.deleteAll(force: true);
              Get.offAll(() => LoginScreen());
            },
          ),
        ],
      );
    }),
    );
  }
}

class CustomDrawerController extends GetxController {
  final unvrfDriverUpdates = false.obs;
  final pendingHospUpdates = false.obs;
  final isHospitalMD = false.obs;

  String? _getRoleFromToken(String token) {
    try {
      final parts = token.split(".");
      if (parts.length != 3) return null;
      String body = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      switch (body.length % 4) {
        case 0:
          break;
        case 1:
          body += '===';
          break;
        case 2:
          body += '==';
          break;
        case 3:
          body += '=';
          break;
      }
      final payload = utf8.decode(base64.decode(body));
      final data = jsonDecode(payload);
      return data["role"]?.toString();
    } catch (_) {
      return null;
    }
  }

  @override
  void onInit() {
    super.onInit();
    refreshRole();
  }

  Future<void> refreshRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("access_token");
      if (token != null) {
        final role = _getRoleFromToken(token);
        if (role == "hospital_md") {
          isHospitalMD.value = true;
          unvrfDriverUpdates.value = false;
          pendingHospUpdates.value = false;
          return;
        }
      }
      isHospitalMD.value = false;
      // Admin-only counters — don't call with MD token (would 403)
      httpPostRequest(route: "/api/v2/admin/drivers/unverified/counter", body: {}).then((response) async {
        final prefs2 = await SharedPreferences.getInstance();
        if (prefs2.getString("unvrf_driver_counter") != response) unvrfDriverUpdates.value = true;
      }).catchError((error) {});
      httpPostRequest(route: "/api/v2/admin/hospitals/pending/counter", body: {}).then((response) async {
        final count = response is Map ? response["count"] : response;
        if (count != null && count.toString() != "0") pendingHospUpdates.value = true;
      }).catchError((error) {});
    } catch (e) {
      safePrint(e);
    }
  }
}
