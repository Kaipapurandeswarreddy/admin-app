import 'package:admin/models/hospital.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';

class HospitalTile extends StatelessWidget {
  const HospitalTile({super.key, required this.hospital, required this.handleDelete, required this.handleEdit});

  final Hospital hospital;
  final Function(Hospital) handleDelete;
  final Function(Hospital) handleEdit;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: const ValueKey(0),
      startActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (ctx) => handleDelete(hospital),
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
            onPressed: (ctx) => handleEdit(hospital),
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
                Text(
                  hospital.name.tr,
                  style: context.textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(width: 60.w),
                Text(
                  hospital.city.tr,
                  style: context.textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            Text(
              "${hospital.timing.start}  =>  ${hospital.timing.end}",
              style: context.textTheme.labelMedium,
            ),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 30.w,
              runSpacing: 10.h,
              children: hospital.services
                  .map((s) => Container(
                        padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 20.h),
                        decoration: BoxDecoration(
                          color: Color(0xfff2f2f2),
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: Text(s.tr, style: context.textTheme.labelMedium),
                      ))
                  .toList(),
            ),
            SizedBox(height: 10.h),
            Text(
              hospital.address.tr,
              style: context.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
