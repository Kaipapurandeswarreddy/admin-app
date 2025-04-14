import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:admin/pages/auth/login/page.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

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
            onTap: () {},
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
            onTap: () {},
          ),
          ExpansionTile(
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
                onTap: () {},
              ),
              ListTile(
                tileColor: context.theme.colorScheme.tertiary,
                textColor: context.theme.colorScheme.onTertiary,
                iconColor: context.theme.colorScheme.onTertiary,
                titleTextStyle: context.textTheme.titleMedium,
                trailing: Icon(Icons.notification_important),
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 50.w),
                  child: Text("Pending"),
                ),
                onTap: () {},
              ),
            ],
          ),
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
                onTap: () {},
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
                onTap: () {},
              ),
              ListTile(
                tileColor: context.theme.colorScheme.tertiary,
                textColor: context.theme.colorScheme.onTertiary,
                iconColor: context.theme.colorScheme.onTertiary,
                titleTextStyle: context.textTheme.titleMedium,
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 50.w),
                  child: Text("Interrupted"),
                ),
                onTap: () {},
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
            onTap: () {},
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

class TestDrawer extends StatelessWidget {
  const TestDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Drawer(
      width: screenSize.width * 2 / 3,
      child: ListView(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            child: FlutterLogo(),
          ),
          ListTile(
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text("List 1"),
            ),
            onTap: () {},
          ),
          ExpansionTile(
            title: Text("Expand me"),
            children: [
              ListTile(
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Text("Child 1"),
                ),
                onTap: () {},
              ),
              ListTile(
                title: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Text("Child 2"),
                ),
                onTap: () {},
              ),
            ],
          ),
          ListTile(
            tileColor: Colors.blueAccent,
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text("List 2"),
            ),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
