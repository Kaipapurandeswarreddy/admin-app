import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'multiSelectDropDown.dart';

export 'multiSelectDropDown.dart';

class CustomDropDown extends StatelessWidget {
  const CustomDropDown({super.key, this.controller, required this.width, required this.leading, required this.title, required this.options, this.error, this.onSelected});

  final TextEditingController? controller;
  final String title;
  final double width;
  final IconData leading;
  final List<DropDownValue> options;
  final Function(DropDownValue?)? onSelected;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w400,
            fontSize: 40.sp,
          ),
        ),
        SizedBox(height: 20.h),
        DropdownMenu(
          width: width,
          onSelected: onSelected,
          controller: controller,
          leadingIcon: SizedBox(
            width: 150.w,
            child: Center(
              child: Icon(
                leading,
                color: Colors.grey,
              ),
            ),
          ),
          trailingIcon: SizedBox(
            width: 100.w,
            child: Center(
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.grey,
              ),
            ),
          ),
          selectedTrailingIcon: SizedBox(
            width: 100.w,
            child: Center(
              child: Icon(
                Icons.keyboard_arrow_up_rounded,
                color: Colors.grey,
              ),
            ),
          ),
          hintText: "-Select-".tr,
          textStyle: TextStyle(
            fontSize: 40.sp,
            color: Colors.black,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Color(0xfff2f2f2),
            contentPadding: EdgeInsets.symmetric(horizontal: 15),
            hintStyle: TextStyle(
              fontSize: 40.sp,
              color: Colors.grey,
            ),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide.none,
              gapPadding: 0,
              borderRadius: BorderRadius.circular(10),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide.none,
              gapPadding: 0,
              borderRadius: BorderRadius.circular(10),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: BorderSide.none,
              gapPadding: 0,
              borderRadius: BorderRadius.circular(10),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: BorderSide.none,
              gapPadding: 0,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          menuStyle: MenuStyle(
            padding: WidgetStatePropertyAll<EdgeInsets>(EdgeInsets.all(0)),
            // maximumSize: WidgetStatePropertyAll(Size.fromWidth(400)),
            alignment: Alignment(-1.01, 1.2),
          ),
          dropdownMenuEntries: options
              .map((o) => DropdownMenuEntry(
                    value: o,
                    label: o.label,
                    leadingIcon: SizedBox(width: 40),
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll<Color>(Color(0xfff2f2f2)),
                      foregroundColor: WidgetStatePropertyAll<Color>(Colors.black),
                      textStyle: WidgetStatePropertyAll<TextStyle>(TextStyle(
                        fontSize: 40.sp,
                      )),
                    ),
                  ))
              .toList(),
        ),
        SizedBox(height: 10.h),
        if (error != null)
          Text(
            error!,
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w400,
              fontSize: 30.sp,
            ),
          ),
      ],
    );
  }
}
