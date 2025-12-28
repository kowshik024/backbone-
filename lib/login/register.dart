import 'package:backbone/login/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../constant/app_colors.dart';
import '../constant/app_images.dart';
import '../utils/action_button.dart';
import '../utils/flutter_custom_text.dart';
import '../utils/flutter_input_field.dart';
import '../utils/gradient_coloured_button.dart';
import '../utils/gradient_text.dart';
import '../utils/image_card.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  // Future<void> _registerUser() async {
  //   if (!_formKey.currentState!.validate()) return;
  //
  //   setState(() {
  //     _isLoading = true;
  //     _errorMessage = null;
  //   });
  //
  //   const String apiUrl = 'https://chitsoft.in/wapp/api/m_api/';
  //   final Map<String, dynamic> requestBody = {
  //     'type': '1011',
  //     'cid': '98387658',
  //     'email': _emailController.text,
  //     'mobile': _mobileController.text,
  //     'name': _nameController.text,
  //     'lt': '123',
  //     'ln': '123',
  //     'device_id': '123',
  //     'token': '123',
  //     'tok': '123',
  //   };
  //
  //   try {
  //     final response = await http.post(
  //       Uri.parse(apiUrl),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode(requestBody),
  //     );
  //
  //     final responseData = jsonDecode(response.body);
  //
  //     if (response.statusCode == 200 && responseData['error'] == 'false') {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(responseData['error_msg'])),
  //       );
  //       Navigator.pushReplacement(
  //         context,
  //         MaterialPageRoute(builder: (ctx) => Login_Screen()),
  //       );
  //     } else {
  //       setState(() {
  //         _errorMessage = responseData['error_msg'] ?? 'Registration failed';
  //       });
  //     }
  //   } catch (e) {
  //     setState(() {
  //       _errorMessage = 'An error occurred. Please try again.';
  //     });
  //   } finally {
  //     setState(() {
  //       _isLoading = false;
  //     });
  //   }
  // }
  Future<void> _register() async {
    final email = _emailController.text.trim();
    final mobile = _mobileController.text.trim();
    final name = _nameController.text.trim();

    // Validate inputs
    if (email.isEmpty || mobile.isEmpty || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address')),
      );
      return;
    }

    if (mobile.length != 10 || !RegExp(r'^\d{10}$').hasMatch(mobile)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 10-digit mobile number')),
      );
      return;
    }

    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name must be at least 2 characters long')),
      );
      return;
    }

    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');


    try {
      final response = await http.post(
        url,
        body: {
          'type': '1011',
          'cid': '98387658',
          'email': email,
          'mobile': mobile,
          'name': name,
          'lt': '145',
          'ln': '145',
          'device_id': '126',
          'token': '123',
          'tok': '123',
        },
      );
      final data = jsonDecode(response.body);
      debugPrint('Response: $data');

      if (response.statusCode == 200) {
        if (data['error_msg'] == 'Register successfully') { // Adjust based on actual API response
          setState(() {
            _isLoading =false;
          });


          showSuccessDialog(context);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Registration successful'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                duration: Duration(seconds: 3),
                showCloseIcon: true,
              ),
            );


          // Navigate to LoginScreen

        } else {
          debugPrint('Error: ${data['error_msg']}');
          final errorMsg = data['error_msg']?.toString() ?? 'Registration failed';
          showAlreadyRegisteredDialog(context);
        }
      } else {
        debugPrint('HTTP error: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server error')),
        );
      }
    } catch (e) {
      debugPrint('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Network error')),
      );
    }
  }
  void showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Icon(Icons.check_circle, color: Colors.green, size: 50),
          content: Text('Registration Successful!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to login screen or perform other actions
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void showAlreadyRegisteredDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Icon(Icons.warning, color: Colors.orange, size: 50),
          content: Text('You are already registered.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Optionally, navigate to login screen or allow the user to try a different email
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }
  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors().blackColor,
      extendBodyBehindAppBar: false,
      extendBody: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors().whiteColor,
        leading: ActionButton(
          url: AppImages().backIcon,
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Login_Screen()),
            );
          },
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(right: 20.w, left: 20.w),
              child: Container(
                alignment: Alignment.centerLeft,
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
                      fontSize: 25.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8.h),
            ImageCard(
              imageUrl: AppImages().goldTree,
              width: 185.w,
              height: 150.h,
              fit: BoxFit.contain,
            ),
            Column(
              children: [
                FlutterCustomText(
                  text: 'Register',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors().whiteColor,
                ),
                SizedBox(height: 13.h),
                SizedBox(
                  height: 44.h,
                  width: 280.w,
                  child: FlutterInputField(
                    controller: _nameController,
                    inputType: TextInputType.text,
                    filled: true,
                    fillColor: AppColors().blackColor,
                    enableBorder: false,
                    hintText: 'Enter Name',
                    verticalContentPadding: 12,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  height: 44.h,
                  width: 280.w,
                  child: FlutterInputField(
                    controller: _mobileController,
                    inputType: TextInputType.phone,
                    filled: true,
                    fillColor: AppColors().blackColor,
                    enableBorder: false,
                    hintText: 'Enter Mobile Number',
                    verticalContentPadding: 12,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your mobile number';
                      }
                      if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                        return 'Please enter a valid 10-digit mobile number';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  height: 44.h,
                  width: 280.w,
                  child: FlutterInputField(
                    controller: _emailController,
                    inputType: TextInputType.emailAddress,
                    filled: true,
                    fillColor: AppColors().blackColor,
                    enableBorder: false,
                    hintText: 'Enter Email',
                    verticalContentPadding: 12,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                          .hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                ),
                if (_errorMessage != null) ...[
                  SizedBox(height: 10.h),
                  FlutterCustomText(
                    text: _errorMessage!,
                    fontSize: 14.sp,
                    color: Colors.red,
                  ),
                ],
                SizedBox(height: 20.h),
                SizedBox(
                  height: 33.h,
                  width: 260.w,
                  child: GradientColoredButton(
                    onTap: _register,
                    child: _isLoading
                        ? CircularProgressIndicator(
                      color: AppColors().whiteColor,
                    )
                        : FlutterCustomText(
                      text: 'Register',
                      color: AppColors().blackColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}