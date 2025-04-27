import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomInputField extends StatelessWidget {
  const CustomInputField(
      {super.key,
      required this.controller,
      required this.title,
      required this.placeholder,
      this.leading,
      this.error,
      required this.textInputType,
      this.maxLines = 1,
      this.readOnly = false});

  final TextEditingController controller;
  final String title;
  final String placeholder;
  final IconData? leading;
  final TextInputType textInputType;
  final int maxLines;
  final bool readOnly;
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
        TextField(
          controller: controller,
          keyboardType: textInputType,
          maxLines: maxLines,
          readOnly: readOnly,
          style: TextStyle(
            fontSize: 40.sp,
            color: Colors.black,
          ),
          decoration: InputDecoration(
            contentPadding: EdgeInsets.all(15),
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
            focusedErrorBorder: OutlineInputBorder(
              borderSide: BorderSide.none,
              gapPadding: 0,
              borderRadius: BorderRadius.circular(10),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: BorderSide.none,
              gapPadding: 0,
              borderRadius: BorderRadius.circular(10),
            ),
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Color(0xfff2f2f2),
            floatingLabelBehavior: FloatingLabelBehavior.never,
            hintText: placeholder,
            hintStyle: TextStyle(
              fontSize: 40.sp,
              color: Colors.grey,
            ),
            prefixIcon: leading != null
                ? SizedBox(
                    width: 150.w,
                    child: Center(
                      child: Icon(
                        leading,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : null,
          ),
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
