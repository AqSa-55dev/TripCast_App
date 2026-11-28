import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:trip_cast/utils/app_colors.dart';
import 'package:trip_cast/view/components/custom_scaffold.dart';

import '../../../components/custom_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return CustomScaffold(isBackgroundGradient: true,
    child: Column( children: [

      Column(crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(padding: EdgeInsets.all(20),
            height: 96.h,
            decoration: BoxDecoration(color: AppColors.primary,shape:  BoxShape.circle, border: Border.all(color: AppColors.pureWhite, width: 3),)
            ,child: Text("H",
              style: TextStyle(
                fontSize: 38.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.pureWhite,
              ),),),
          
          Text("Hiba",
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),),

          Text("hiba@gmail.com",
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.muted_grey,
            ),),
          Custombutton(
            buttonText: "Edit Profile",
            buttonColor: AppColors.pureWhite,
            TextColor: AppColors.primary,
            BorderColor: AppColors.primary,
          ),
        ],
      ),
      
      Text("App Preferences", 
        style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w900,
        color: AppColors.muted_grey,
      ),)

    ],

    )
      ,)
        ;
  }
}
