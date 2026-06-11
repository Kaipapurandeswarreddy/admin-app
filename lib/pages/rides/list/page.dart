import 'package:admin/models/ride.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class RidesListScreen extends StatelessWidget {
  const RidesListScreen({super.key, required this.title, required this.rides});

  final String title;
  final List<Ride> rides;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: context.textTheme.headlineMedium!.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Scrollbar(
          thickness: 5,
          trackVisibility: true,
          thumbVisibility: true,
          child: SingleChildScrollView(
            child: Column(
              children: rides.map((r) => RideDataTile(data: r)).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class RideDataTile extends StatelessWidget {
  const RideDataTile({super.key, required this.data});

  final Ride data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 50.w),
      margin: EdgeInsets.symmetric(vertical: 30.h, horizontal: 50.w),
      width: double.maxFinite,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50.r),
        color: Colors.white,
        boxShadow: [BoxShadow(blurRadius: 5.0, spreadRadius: 1.0, color: Colors.grey.shade400)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.pickupAddress.tr,
                  textAlign: TextAlign.start,
                  style: context.textTheme.titleMedium?.copyWith(fontSize: 35.sp),
                ),
              ),
              SizedBox(width: 20.w),
              Icon(Icons.arrow_forward, size: 70.sp),
              SizedBox(width: 20.w),
              Expanded(
                child: Text(
                  data.dropAddress.tr,
                  textAlign: TextAlign.end,
                  style: context.textTheme.titleMedium?.copyWith(fontSize: 35.sp),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Text(
                data.time!.start,
                style: context.textTheme.labelMedium,
              ),
              Spacer(),
              Text(
                DateFormat("dd-MM-yyyy").format(data.createdAt.toLocal()),
                style: context.textTheme.labelMedium,
              ),
              Spacer(),
              Text(
                data.time!.end,
                style: context.textTheme.labelMedium,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                "Trip: ".tr + "${data.distance} " + "km".tr,
                style: context.textTheme.titleMedium,
              ),
              Text(
                "Cost: ".tr + "\u{20B9} ${data.cost}",
                style: context.textTheme.titleMedium,
              ),
            ],
          ),
          Divider(),
          Row(
            children: [
              Expanded(
                child: Text(
                  "User: ".tr + "${data.userId}",
                  style: context.textTheme.titleMedium,
                ),
              ),
              Spacer(),
              Expanded(
                child: Text(
                  "Driver: ".tr + "${data.driverId}",
                  style: context.textTheme.titleMedium,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
