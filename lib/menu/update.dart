import 'package:backbone/menu/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constant/app_colors.dart';
import '../utils/flutter_custom_text.dart';
import '../utils/gradient_coloured_button.dart';
import '../utils/gradient_text.dart';

class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  final String playStoreUrl = 'https://play.google.com/store/apps/details?id=com.smartglobal.backbone&hl=en_IN'; // ✅ Update this with actual package name

  Future<void> _launchPlayStore() async {
    final Uri url = Uri.parse(playStoreUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $playStoreUrl';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          'Update',
          style: GoogleFonts.inriaSans(color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(top: 80.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(image: AssetImage("assets/update2.png")),
            SizedBox(height: 10.h),
            GradientText(text: "New Update is Available", fontSize: 18.sp),
            SizedBox(height: 10.h),
            Text(
              'Update your application\nto the latest version',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            GradientText(
              text:
              "A brand new version of the Backbone app is\navailable in the Play Store. Please update your\napp to enjoy all the latest features!",
              fontSize: 14,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 200.h),
            Padding(
              padding: EdgeInsets.only(left: 50.w, right: 50.w),
              child: SizedBox(
                height: 44.h,
                width: 300.w,
                child: GradientColoredButton(
                  onTap: _launchPlayStore,
                  child: FlutterCustomText(
                    text: 'Update',
                    color: AppColors().blackColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
