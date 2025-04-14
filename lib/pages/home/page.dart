import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'drawer.dart';
import 'controller.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: CustomDrawer(),
      appBar: AppBar(
        title: Text(
          "ambigo",
          style: context.textTheme.headlineLarge!.copyWith(fontSize: 60.sp),
        ),
        actions: [
          Text(
            "Admin App",
            style: context.textTheme.headlineSmall,
          ),
          SizedBox(width: 20),
        ],
      ),
    );
  }
}
