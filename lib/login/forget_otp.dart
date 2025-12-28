import 'dart:async';
import 'dart:convert';
import 'package:backbone/login/login_screen.dart';
import 'package:backbone/login/reset_pasword.dart';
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


// OTP PAGE
class Forgot_otp extends StatefulWidget {
  final String mobileNumber;
  final String cusId; // 👈 Add this

  Forgot_otp({super.key, required this.mobileNumber, required this.cusId});

  @override
  State<Forgot_otp> createState() => _Forgot_otpState();
}

class _Forgot_otpState extends State<Forgot_otp> {
  TextEditingController otpController = TextEditingController();
  int countdown = 30;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    startCountdown();
  }

  void startCountdown() {
    timer?.cancel();
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (countdown > 0) {
        setState(() {
          countdown--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void verifyOTP() async {
    final url = Uri.parse("https://chitsoft.in/wapp/api/m_api/");

    try {
      final response = await http.post(
        url,
        body: {
          'type': '1003',
          "cid": "47157172",
          "mobile": widget.mobileNumber,
          "otp": otpController.text,
          "id": widget.cusId, // 👈 Use the passed cusId
          'device_id':'123',
          'lt':'123',
          'ln':'123'
        },
      );
      final data = json.decode(response.body);
      debugPrint("Response: $data");

      if (response.statusCode == 200 ) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ResetPasword(id:widget.cusId)),
        );

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("OTP Verification failed")),
        );
      }
    } catch (e) {
      debugPrint("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Network error")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String maskedNumber = widget.mobileNumber.replaceRange(2, 8, '*' * 6);

    return Scaffold(
      appBar: AppBar(
        leading: ActionButton(
          url: AppImages().backIcon,
          onTap: () => Navigator.pop(context),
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
                padding: EdgeInsets.symmetric(horizontal: 20),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FlutterCustomText(
                    text:
                    'We have sent you a verification code to your \nphone number +91 $maskedNumber',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w300,
                    color: AppColors().whiteColor,
                  ),
                  FlutterCustomText(
                    text: 'Enter OTP',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors().whiteColor,
                  ),
                ],
              ),
              SizedBox(height: 12.sp),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 30.w),
                child: Pinput.builder(
                  length: 6,
                  controller: otpController,
                  builder: (context, pinItemBuilderState) {
                    return ShaderMask(
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          colors: AppColors().gradients,
                        ).createShader(bounds);
                      },
                      child: Container(
                        padding: EdgeInsets.all(1.r),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Container(
                          height: 40.h,
                          width: 40.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6.r),
                            color: AppColors().blackColor,
                          ),
                          child: Text(
                            pinItemBuilderState.value,
                            style: TextStyle(
                              fontSize: 18.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "${countdown}s",
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  SizedBox(width: 100.w),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        countdown = 30;
                        startCountdown();
                        verifyOTP();
                      });
                    },
                    child: GradientText(
                      text: "Resend OTP?",
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 50.w),
                child: SizedBox(
                  height: 44.h,
                  width: 320.w,
                  child: GradientColoredButton(
                    onTap: verifyOTP,
                    child: FlutterCustomText(
                      text: 'VERIFY',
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