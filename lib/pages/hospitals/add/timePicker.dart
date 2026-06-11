import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CustomTimePicker extends StatefulWidget {
  const CustomTimePicker({super.key, required this.onUpdate, required this.title, this.pickedTime});

  final String title;
  final Function(String) onUpdate;
  final String? pickedTime;

  @override
  State<CustomTimePicker> createState() => _CustomTimePickerState();
}

class _CustomTimePickerState extends State<CustomTimePicker> {
  String? pickedTime;

  @override
  void initState() {
    super.initState();
    if (widget.pickedTime != null) {
      setState(() {
        pickedTime = widget.pickedTime;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w400,
            fontSize: 40.sp,
          ),
        ),
        Spacer(),
        if (pickedTime != null)
          Text(
            pickedTime!,
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w400,
              fontSize: 40.sp,
            ),
          ),
        SizedBox(width: 40.w),
        if (pickedTime == null)
          ElevatedButton(
            onPressed: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.now(),
                builder: (context, child) {
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
                    child: child!,
                  );
                },
              );
              if (time != null) {
                final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
                final minute = time.minute.toString().padLeft(2, '0');
                final period = time.period == DayPeriod.am ? 'AM' : 'PM';
                final timeAsString = '$hour:$minute $period';

                setState(() {
                  pickedTime = timeAsString;
                });
                widget.onUpdate(timeAsString);
              }
            },
            style: ElevatedButton.styleFrom(
              elevation: 3,
              foregroundColor: context.theme.colorScheme.onSurface,
              backgroundColor: context.theme.colorScheme.surface,
              minimumSize: Size.zero,
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 50.w),
            ),
            child: Text(
              "Select".tr,
              style: TextStyle(fontSize: 40.sp),
            ),
          ),
        if (pickedTime != null)
          IconButton(
            onPressed: () async {
              final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
              if (time != null) {
                final timeAsString = time.format(context);
                setState(() {
                  pickedTime = timeAsString;
                });
                widget.onUpdate(timeAsString);
              }
            },
            icon: Icon(Icons.edit, color: context.theme.colorScheme.onSurface),
          ),
      ],
    );
  }
}
