import 'dart:async';
import 'dart:convert';

import 'package:backbone/constant/app_colors.dart';
import 'package:backbone/constant/app_images.dart';
import 'package:backbone/login/bottom_navigation/home_screen.dart';
import 'package:backbone/login/forgot_password.dart';
import 'package:backbone/login/otp_screen.dart';
import 'package:backbone/login/register.dart';
import 'package:backbone/login/welcome_screen.dart';
import 'package:backbone/utils/action_button.dart';
import 'package:backbone/login/bottom_navigation/bottom_navigation_screen.dart';
import 'package:backbone/utils/flutter_custom_text.dart';
import 'package:backbone/utils/flutter_input_field.dart' show FlutterInputField;
import 'package:backbone/utils/flutter_text_button.dart';
import 'package:backbone/utils/gradient_border_color.dart';
import 'package:backbone/utils/gradient_coloured_button.dart';
import 'package:backbone/utils/gradient_icon.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:backbone/utils/image_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_services.dart' as globals;
import '../services/device_info.dart';
import '../services/location.dart';
import '../utils/svg_image.dart';
import 'guest_mode.dart';

class Login_Screen extends StatefulWidget {
  const Login_Screen({super.key});

  @override
  State<Login_Screen> createState() => _Login_ScreenState();
}

class _Login_ScreenState extends State<Login_Screen>
    with WidgetsBindingObserver {
  final TextEditingController chitIdController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> form = GlobalKey<FormState>();
  bool isPasswordObscure = true;
  bool rememberMe = false;
  double? latitude;
  double? longitude;
  String? deviceId;

  bool _isloading =false;

  bool locationFetched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSavedCredentials();

    initDeviceInfo();
  }

  void initDeviceInfo() async {
    deviceId = await getDeviceId();
    setState(() {}); // This updates the UI if needed
    print("Device ID: $deviceId");
  }

  void _fetchLocation() {
    LocationService.getLocation(context, (lat, long) {
      setState(() {
        latitude = lat;
        longitude = long;
        locationFetched = true;
      });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !locationFetched) {
      _fetchLocation();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    globals.globalCustomerId = prefs.getString('customerId');
    globals.globalCustomerName = prefs.getString('customerName');
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      rememberMe = prefs.getBool('rememberMe') ?? false;
      if (rememberMe) {
        chitIdController.text = prefs.getString('chitId') ?? '';
        passwordController.text = prefs.getString('password') ?? '';
      }
    });
  }

  Future<void> _saveCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString('chitId', chitIdController.text);
      await prefs.setString('password', passwordController.text);
      await prefs.setBool('rememberMe', true);
    } else {
      await prefs.remove('chitId');
      await prefs.remove('password');
      await prefs.setBool('rememberMe', false);
    }
  }

  Future Login({required String chitId, required String password}) async {
    Uri url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');

    try {
      debugPrint('Started fetching...');
      final response = await http.post(
        url,
        body: {
          'type': '1001',
          'cid': '98387658',
          'user': chitId,
          'password': password,
          'lt': '123',
          'ln': '123',
          'device_id': deviceId.toString(),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['error'] == false) {
          debugPrint('Response data: $data');
          globals.globalCustomerId = data['led_id'].toString();
          globals.globalCustomerName = data['name'].toString();
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            'customer_id',
            globals.globalCustomerId.toString(),
          );
          await prefs.setString(
            'customer_name',
            globals.globalCustomerName.toString(),
          );
          
          print(prefs.get('customer_id'));
          await prefs.setString('customer_email', '');
          await prefs.setString('customer_address', data['address'].toString());
          await prefs.setString('customer_phone', data['mobile'].toString());
          if (rememberMe) {
            await prefs.setBool('rememberMe', true);
            await prefs.setString('chitId', chitId);
            await prefs.setString('password', password);
          } else {
            await prefs.setBool('rememberMe', false);
            await prefs.remove('chitId');
            await prefs.remove('password');
          }


          print(globals.globalCustomerId);
          print(latitude);
          print(longitude);
          print(deviceId);
          await prefs.setString('device_id', deviceId.toString());
          await prefs.setString('latitude', latitude.toString());
          await prefs.setString('longitude', longitude.toString());

          await prefs.setBool('isLoggedIn', true);
          await _saveCredentials(); // Save login form values

          await _saveCredentials(); // Save credentials after successful login

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Bottom_Navigation()),
          );
        } else {
          print(data['error_msg']);
          final errorMsg = data['error_msg']?.toString() ?? 'Login failed';
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(errorMsg)));
        }
      } else {
        debugPrint('Server responded with status: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Yor are not register')),
        );
      }
    } catch (error) {
      debugPrint('Error in fetching: ${error.toString()}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Network error: ${error.toString()}')),
      );
    }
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
              MaterialPageRoute(builder: (context) => Welcome_Screen()),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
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
              SizedBox(height: 12.h),
              ImageCard(
                imageUrl: AppImages().goldTree,
                width: 185.w,
                height: 150.h,
                fit: BoxFit.contain,
              ),
              Container(
                padding: EdgeInsets.only(left: 40.w, right: 40.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  // children: [
                  //   // FlutterCustomText(
                  //   //   text: 'Login',
                  //   //   fontSize: 20.sp,
                  //   //   fontWeight: FontWeight.w700,
                  //   //   color: AppColors().whiteColor,
                  //   // ),
                  //   // SizedBox(height: 13.h),
                  //   // SizedBox(
                  //   //   height: 44.h,
                  //   //   width: 280.w,
                  //   //   child: FlutterInputField(
                  //   //     controller: chitIdController,
                  //   //     inputType: TextInputType.text,
                  //   //     filled: true,
                  //   //     fillColor: AppColors().blackColor,
                  //   //     enableBorder: false,
                  //   //     hintText: 'Enter User Name',
                  //   //     verticalContentPadding: 12,
                  //   //
                  //   //   ),
                  //   // ),
                  //   // SizedBox(height: 20.h),
                  //   // SizedBox(
                  //   //   height: 44.h,
                  //   //   width: 280.w,
                  //   //   child: FlutterInputField(
                  //   //     verticalContentPadding: 12,
                  //   //     controller: passwordController,
                  //   //     inputType: TextInputType.text,
                  //   //     filled: true,
                  //   //     fillColor: AppColors().blackColor,
                  //   //     enableBorder: false,
                  //   //     obscure: isPasswordObscure,
                  //   //     hintText: 'Enter Password',
                  //   //     suffixIcon: IconButton(
                  //   //       icon: GradientIcon(
                  //   //         child:
                  //   //             isPasswordObscure
                  //   //                 ? Icon(
                  //   //                   Icons.visibility_off_outlined,
                  //   //                   color: AppColors().whiteColor,
                  //   //                 )
                  //   //                 : Icon(
                  //   //                   Icons.visibility_outlined,
                  //   //                   color: AppColors().whiteColor,
                  //   //                 ),
                  //   //       ),
                  //   //       onPressed: () {
                  //   //         setState(() {
                  //   //           isPasswordObscure = !isPasswordObscure;
                  //   //         });
                  //   //       },
                  //   //     ),
                  //   //   ),
                  //   // ),
                  //   // Row(
                  //   //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //   //   children: [
                  //   //     Row(
                  //   //       children: [
                  //   //         Checkbox(
                  //   //           value: rememberMe,
                  //   //           onChanged: (value) {
                  //   //             setState(() {
                  //   //               rememberMe = value ?? false;
                  //   //             });
                  //   //           },
                  //   //           activeColor: AppColors().whiteColor,
                  //   //           checkColor: AppColors().blackColor,
                  //   //           side: BorderSide(color: AppColors().whiteColor),
                  //   //         ),
                  //   //         GradientText(
                  //   //           text: 'Remember Me',
                  //   //           fontSize: 12.sp,
                  //   //           fontWeight: FontWeight.w400,
                  //   //         ),
                  //   //       ],
                  //   //     ),
                  //   //     FlutterTextButton(
                  //   //       onPresssed: () {
                  //   //         Navigator.push(
                  //   //           context,
                  //   //           MaterialPageRoute(
                  //   //             builder: (context) => Forget_password(),
                  //   //           ),
                  //   //         );
                  //   //       },
                  //   //       child: GradientText(
                  //   //         text: 'ForgotPassword?',
                  //   //         fontSize: 12.sp,
                  //   //         fontWeight: FontWeight.w400,
                  //   //         decoration: TextDecoration.underline,
                  //   //       ),
                  //   //     ),
                  //   //   ],
                  //   // ),
                  // ],
                ),
              ),
              Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // SizedBox(
                    //   height: 44.h,
                    //   width: 260.w,
                    //   child: GradientColoredButton(
                    //     onTap: () {
                    //       if (chitIdController.text.isEmpty &&
                    //           passwordController.text.isEmpty) {
                    //         ScaffoldMessenger.of(context).showSnackBar(
                    //           SnackBar(
                    //             content: Text('Please Enter ID & password'),
                    //           ),
                    //         );
                    //       } else if (passwordController.text.isEmpty) {
                    //         ScaffoldMessenger.of(context).showSnackBar(
                    //           SnackBar(content: Text('Please Enter Password')),
                    //         );
                    //       } else if (chitIdController.text.isEmpty) {
                    //         ScaffoldMessenger.of(context).showSnackBar(
                    //           SnackBar(content: Text('Please Enter ID')),
                    //         );
                    //       } else {
                    //         Login(
                    //           chitId: chitIdController.text,
                    //           password: passwordController.text,
                    //         );
                    //         setState(() {
                    //           _isloading=true;
                    //         });
                    //
                    //       }
                    //     },
                    //     child: FlutterCustomText(
                    //       text: 'Login',
                    //       color: AppColors().blackColor,
                    //     ),
                    //   ),
                    // ),
                    // SizedBox(height: 15.h),
                    // FlutterCustomText(
                    //   text: '(Or) login with',
                    //   color: Colors.white,
                    //   fontWeight: FontWeight.w400,
                    // ),
                    // SizedBox(height: 15.h),
                    SizedBox(height: 30.h,),
                    SizedBox(
                      height: 44.h,
                      width: 260.w,
                      child: GradientBorderedButton(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NumberOTP(),
                            ),
                          );
                        },
                        child: GradientText(text: 'Mobile Number'),
                      ),
                    ),
                    // SizedBox(
                    //   height: 33.h,
                    //   width: 260.w,
                    //   child: GradientColoredButton(
                    //     onTap: () {
                    //       Navigator.push(context, MaterialPageRoute(builder: (context)=>Register()));
                    //     },
                    //     child: FlutterCustomText(
                    //       text: 'Register',
                    //       color: AppColors().blackColor,
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => GuestMode()),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // FlutterCustomText(
                    //   text: "Guest mode",
                    //   color: Colors.white,
                    //   fontWeight: FontWeight.w400,
                    // ),
                    GradientText(text: 'Guest mode'),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
