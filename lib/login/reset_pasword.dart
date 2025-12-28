import 'dart:convert';

import 'package:backbone/constant/app_colors.dart';
import 'package:backbone/constant/app_images.dart';
import 'package:backbone/login/login_screen.dart';
import 'package:backbone/utils/action_button.dart';
import 'package:backbone/utils/flutter_custom_text.dart';
import 'package:backbone/utils/flutter_input_field.dart';
import 'package:backbone/utils/gradient_coloured_button.dart';
import 'package:backbone/utils/gradient_icon.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:backbone/utils/image_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

import '../services/api_services.dart' as globals;

class ResetPasword extends StatefulWidget {
  final String id;
  const ResetPasword({super.key, required this.id});




  @override
  State<ResetPasword> createState() => _ResetPaswordState();
}

class _ResetPaswordState extends State<ResetPasword> {
  final TextEditingController enternewPasswordController = TextEditingController();
  final TextEditingController confirmNewPasswordController = TextEditingController();

  bool isPasswordObscure = true;
  bool isConfirmPasswordObscure = true;

  Future<void> resetPassword({
    required String userId,
    required String newPassword,
    required String confirmPassword,
  }) async {
    Uri url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');

    try {
      final response = await http.post(
        url,
        body: {
          'type': '1050',
          'cid': '98387658',
          'password': newPassword,
          'con_password': confirmPassword,
          'lt': '123',
          'ln': '123',
          'device_id': '1234',
          'id': widget.id,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['error'] == false) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Password updated successfully!')),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Login_Screen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['error_msg'] ?? 'Password update failed')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Server error: ${response.statusCode}')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Network error: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: ActionButton(
          url: AppImages().backIcon,
          onTap: () {
            Navigator.pop(context);
          },
        ),
      ),
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.only(left: 20.w, right: 20.w),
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
            SizedBox(
              height: 44.h,
              width: 320.w,
              child: FlutterInputField(
                controller: enternewPasswordController,
                inputType: TextInputType.text,
                filled: true,
                fillColor: AppColors().blackColor,
                enableBorder: false,
                obscure: isPasswordObscure,
                hintText: 'Enter New Password',
                verticalContentPadding: 10,
                suffixIcon: IconButton(
                  icon: GradientIcon(
                    child: isPasswordObscure
                        ? Icon(Icons.visibility_off_outlined, color: AppColors().whiteColor)
                        : Icon(Icons.visibility_outlined, color: AppColors().whiteColor),
                  ),
                  onPressed: () {
                    setState(() {
                      isPasswordObscure = !isPasswordObscure;
                    });
                  },
                ),
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              height: 44.h,
              width: 320.w,
              child: FlutterInputField(
                controller: confirmNewPasswordController,
                inputType: TextInputType.text,
                filled: true,
                fillColor: AppColors().blackColor,
                enableBorder: false,
                obscure: isConfirmPasswordObscure,
                hintText: 'Confirm New Password',
                verticalContentPadding: 10,
                suffixIcon: IconButton(
                  icon: GradientIcon(
                    child: isConfirmPasswordObscure
                        ? Icon(Icons.visibility_off_outlined, color: AppColors().whiteColor)
                        : Icon(Icons.visibility_outlined, color: AppColors().whiteColor),
                  ),
                  onPressed: () {
                    setState(() {
                      isConfirmPasswordObscure = !isConfirmPasswordObscure;
                    });
                  },
                ),
              ),
            ),
            SizedBox(height: 50.h),
            SizedBox(
              height: 44.h,
              width: 320.w,
              child: GradientColoredButton(
                onTap: () {
                  String newPassword = enternewPasswordController.text.trim();
                  String confirmPassword = confirmNewPasswordController.text.trim();

                  if (newPassword.isEmpty || confirmPassword.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill both fields')),
                    );
                  } else if (newPassword != confirmPassword) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Passwords do not match')),
                    );
                  } else {
                    resetPassword(
                      userId: globals.globalCustomerId.toString(),
                      newPassword: newPassword,
                      confirmPassword: confirmPassword,
                    );
                  }
                },
                child: FlutterCustomText(
                  text: 'Reset Password',
                  color: AppColors().blackColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
