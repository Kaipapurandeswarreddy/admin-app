import 'package:admin/models/hospital_city.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';

class HospitalCityTile extends StatelessWidget {
  const HospitalCityTile({super.key, required this.city, required this.handleEdit, required this.handleDelete, required this.handleSync});

  final HospitalCity city;
  final Function(HospitalCity) handleEdit;
  final Function(HospitalCity) handleDelete;
  final Function(HospitalCity) handleSync;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: const ValueKey(0),
      startActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (ctx) => handleDelete(city),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: "Delete",
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (ctx) => handleEdit(city),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: "Edit",
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 60.w),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide()),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    city.name,
                    style: context.textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 60.w),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 20.w),
                  decoration: BoxDecoration(
                    color: city.enabled ? Colors.green : Colors.grey,
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Text(
                    city.enabled ? "Enabled" : "Disabled",
                    style: context.textTheme.labelMedium!.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              "Radius: ${city.radiusKm.toStringAsFixed(1)} km • Cap: ${city.maxPerCategory}/cat",
              style: context.textTheme.labelMedium,
            ),
            Text(
              "Last synced: ${city.lastFetchedText}",
              style: context.textTheme.labelMedium,
            ),
            SizedBox(height: 16.h),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => handleSync(city),
                icon: Icon(Icons.sync, size: 36.w),
                label: Text("Sync this area", style: TextStyle(fontSize: 28.sp)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF520D), foregroundColor: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
