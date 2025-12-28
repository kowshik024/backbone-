import 'dart:async';
import 'dart:convert';
import 'package:backbone/login/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import '../constant/app_colors.dart';
import '../constant/app_images.dart';
import '../utils/action_button.dart';
import '../utils/flutter_custom_text.dart';
import '../utils/flutter_input_field.dart';
import '../utils/gradient_coloured_button.dart';
import '../utils/gradient_text.dart';
import '../utils/image_card.dart';
import '../utils/svg_image.dart';
import 'package:http/http.dart' as http;

import 'forget_otp.dart';

class Forget_password extends StatefulWidget {
  Forget_password({super.key});

  @override
  State<Forget_password> createState() => _Forget_passwordState();
}

class _Forget_passwordState extends State<Forget_password> {
  TextEditingController mobilenumberController = TextEditingController();

  Future<void> getOtp({required String mobile}) async {
    Uri url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');

    try {
      debugPrint('Started fetching OTP for $mobile');

      final response = await http.post(
        url,
        body: {
          'type': '1002',
          'cid': '98387658',
          'mobile': mobile,
          'lt': '123',
          'ln': '123',
          'device_id': '1234',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print(data);

        if (data['error'] == false) {
          debugPrint('OTP sent successfully: $data');
          final String cusId = data['cus_id'].toString(); // Extracting cusId

          debugPrint('OTP sent. Navigating with cusId: $cusId');


          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Forgot_otp(
                mobileNumber: mobile,
                cusId: cusId,
              ),
            ),
          );
        } else {
          debugPrint('Failed response: $data');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['error_msg'] ?? 'Failed to send OTP')),
          );
        }
      } else {
        debugPrint('HTTP error: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Server error: ${response.statusCode}')),
        );
      }
    } catch (error) {
      debugPrint('Exception: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: ActionButton(
          url: AppImages().backIcon,
          onTap: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors().whiteColor,
      ),
      backgroundColor: AppColors().blackColor,
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GradientText(
                      text: 'Welcome to',
                      fontSize: 35.sp,
                      fontWeight: FontWeight.w300,
                    ),
                    GradientText(
                      text: 'Backbone Chit Funds',
                      fontSize: 30.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
              ),
              ImageCard(
                imageUrl: AppImages().goldTree,
                width: 184.w,
                height: 150.h,
                fit: BoxFit.contain,
              ),
              FlutterCustomText(
                text: 'OTP',
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: AppColors().whiteColor,
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FlutterCustomText(
                      text: 'Enter Your Mobile Number',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w300,
                      color: AppColors().whiteColor,
                    ),
                    SizedBox(height: 15.h),
                    FlutterInputField(
                      controller: mobilenumberController,
                      inputType: TextInputType.number,
                      filled: true,
                      fillColor: AppColors().blackColor,
                      enableBorder: false,
                      verticalContentPadding: 10,
                      hintText: 'Enter Mobile Number',
                      maxLength: 10,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 50.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 50.w),
                child: SizedBox(
                  height: 44,
                  width: 300,
                  child: GradientColoredButton(
                    onTap: () async {
                      String mobile = mobilenumberController.text;
                      if (mobile.length == 10) {
                        await getOtp(mobile: mobile);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                            Text("Please enter a valid 10-digit number"),
                          ),
                        );
                      }
                    },
                    child: FlutterCustomText(
                      text: 'Send OTP',
                      color: AppColors().blackColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

