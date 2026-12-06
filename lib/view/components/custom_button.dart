import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/app_colors.dart';

class Custombutton extends StatelessWidget {
  final String buttonText;
  final Color buttonColor;
  final Color TextColor;
  final bool? showBoxShadow;
  final Color? BorderColor;
  final BorderRadiusGeometry? borderRadius;
  final double? fontSize;
  final bool? isLoading;
  final void Function()? onButtonTap;

  const Custombutton({
    super.key,
    required this.buttonText,
    required this.buttonColor,
    required this.TextColor,
    this.onButtonTap,
    this.showBoxShadow,
    this.BorderColor,
    this.borderRadius,
    this.fontSize,
    this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: borderRadius as BorderRadius?, // Keeps ripple effect inside rounded corners
      onTap: isLoading == true ? null : onButtonTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h), // Prevents text from touching borders
        height: 48.h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(
            color: BorderColor ?? AppColors.border_grey,
            width: 2,
          ),
          color: buttonColor,
          boxShadow: [
            if (showBoxShadow == true)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                spreadRadius: 2,
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Center(
          child: isLoading == true
              ? SizedBox(
                  height: 22.h,
                  width: 22.w,
                  child: CircularProgressIndicator(
                    color: TextColor,
                    strokeWidth: 2.5,
                  ),
                )
              : FittedBox(
                  fit: BoxFit.scaleDown, // Shrinks text slightly only when button width is tight
                  child: Text(
                    buttonText,
                    maxLines: 1,
                    style: TextStyle(
                      color: TextColor,
                      fontSize: fontSize ?? 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
