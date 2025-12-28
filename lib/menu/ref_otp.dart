import 'dart:async';
import 'dart:convert';
import 'package:backbone/login/login_screen.dart';
import 'package:backbone/menu/register.dart';
import 'package:backbone/services/api_services.dart' as globals;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constant/app_colors.dart';
import '../constant/app_images.dart';
import '../services/device_info.dart';
import '../services/location.dart';
import '../utils/action_button.dart';
import '../utils/flutter_custom_text.dart';
import '../utils/flutter_input_field.dart';
import '../utils/gradient_coloured_button.dart';
import '../utils/gradient_text.dart';
import '../utils/image_card.dart';
import '../utils/svg_image.dart';
import 'package:http/http.dart' as http;



class Ref extends StatefulWidget {
  Ref({super.key});

  @override
  State<Ref> createState() => _RefState();
}

class _RefState extends State<Ref> with WidgetsBindingObserver {
  TextEditingController mobilenumberController = TextEditingController();
  double? latitude;
  double? longitude;
  String? deviceId;
  bool isButtonDisabled = false;
  bool locationFetched = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
      //  _fetchLocation();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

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
          'device_id': deviceId.toString(),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print(data);

        if (data['error_msg'] == 'Allow to next page') {
          debugPrint('OTP sent successfully: $data');
          final String cusId = data['cus_id'].toString(); // Extracting cusId

          debugPrint('OTP sent. Navigating with cusId: $cusId');
          setState(() {
            _isLoading = true; // Set loading to true only after successful OTP send
          });

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Ref1(
                mobileNumber: mobile,
                cusId: cusId,
                latitude: latitude.toString(),
                longitude: longitude.toString(),
                deviceId: deviceId.toString(),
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
                      if (mobile.length == 10 && RegExp(r'^\d{10}$').hasMatch(mobile)) {
                        try {
                          setState(() {
                            _isLoading = true;
                          });
                          await getOtp(mobile: mobile);
                          if (mounted) {
                            setState(() {
                              _isLoading = false;
                            });
                            // Optionally navigate to OTP verification screen
                          }
                        } catch (e) {
                          if (mounted) {
                            setState(() {
                              _isLoading = false;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Failed to send OTP: $e"),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      } else {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Please enter a valid 10-digit number"),
                              duration: Duration(seconds: 2),
                              action: SnackBarAction(label: 'Dismiss', onPressed: () {}),
                            ),
                          );
                        }
                      }
                    },
                    child: _isLoading
                        ? CircularProgressIndicator()
                        : FlutterCustomText(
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

// OTP PAGE
class Ref1 extends StatefulWidget {
  final String mobileNumber;
  final String cusId; // 👈 Add this
  final String latitude;
  final String longitude;
  final String deviceId;

  Ref1({
    super.key,
    required this.mobileNumber,
    required this.cusId,
    required this.latitude,
    required this.longitude,
    required this.deviceId,
  });

  @override
  State<Ref1> createState() => _Ref1State();
}

class _Ref1State extends State<Ref1> {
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
   String a ='';
  double? latitude;
  double? longitude;
  String? deviceId;
  void verifyOTP() async {
    final url = Uri.parse("https://chitsoft.in/wapp/api/m_api/");

    try {
      final response = await http.post(
        url,
        body: {
          'type': '1003',
          "cid": "98387658",
          "mobile": widget.mobileNumber,
          "otp": otpController.text,
          'lt': '123',
          'ln': '123',
          'device_id': '1234',
        },
      );
      final data = json.decode(response.body);
      debugPrint("Response: $data");

      if (response.statusCode == 200) {
        if (data['error_msg'] == 'Login Successful') {
          print(data);
          globals.globalCustomerId = data['led_id'].toString();
          final id =data['led_id'].toString();
          globals.globalCustomerName = data['uname'].toString();
          a = data['uname'].toString();
          print(a);

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            'customer_id',
            globals.globalCustomerId.toString(),
          );
          await prefs.setString(
            'customer_name',
            globals.globalCustomerName.toString(),
          );
          await prefs.setString('customer_email', '');
          await prefs.setString('customer_address', data['address'].toString());
          await prefs.setString('customer_phone', data['mobile'].toString());

          print(globals.globalCustomerId);
          print(latitude);
          print(longitude);
          print(deviceId);
          await prefs.setString('device_id', deviceId.toString());
          await prefs.setString('latitude', latitude.toString());
          await prefs.setString('longitude', longitude.toString());




          // Navigator.pushReplacement(
          //   context,
          //   MaterialPageRoute(builder: (_) => Bottom_Navigation()),
          //
          // );

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Register_Ref(
                name: id,
                mobile: widget.mobileNumber,
                email: '', // or data['email']?.toString() if available
              ),
            ),
          );
          print('www$id');
        } else {
          print(data['error_msg']);
          final errorMsg = data['error_msg']?.toString() ?? 'Login failed';
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(errorMsg)));
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("OTP Verification failed")));
      }
    } catch (e) {
      debugPrint("Error: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Network error")));
    }
  }
  Future<void> getOtp({required String mobile}) async {
    Uri url = Uri.parse('https://chitsoft.in/wapp/api/mobile3/');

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
          'device_id': deviceId.toString(),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print(data);

        if (data['error_msg'] == 'Allow to next page') {
          debugPrint('OTP sent successfully: $data');

          // ✅ Snackbar for OTP sent
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("OTP has been sent successfully"),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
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
        const SnackBar(content: Text('Something went wrong. Please try again.')),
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
                        getOtp(mobile: widget.mobileNumber);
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
