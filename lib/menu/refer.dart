import 'package:backbone/constant/app_images.dart';
import 'package:backbone/login/bottom_navigation/notification_screen.dart';
import 'package:backbone/menu/alreadyagent.dart';
import 'package:backbone/menu/ref_otp.dart';
import 'package:backbone/menu/register.dart';
import 'package:backbone/menu/settings.dart';
import 'package:backbone/utils/action_button.dart';
import 'package:backbone/utils/gradient_container.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:backbone/utils/image_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gif_view/gif_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constant/app_colors.dart';
import '../services/api_services.dart';
import '../utils/flutter_custom_text.dart';
import '../utils/flutter_input_field.dart';
import '../utils/gradient_coloured_button.dart';

class ReferAndEarnScreen extends StatefulWidget {
  @override
  State<ReferAndEarnScreen> createState() => _ReferAndEarnScreenState();
}

class _ReferAndEarnScreenState extends State<ReferAndEarnScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  bool isLoading = false;

  final String? whatsappNumber = "99440 00954"; // Replace with actual number
  Future<void> registerReferral() async {
    final name = nameController.text.trim();
    final mobile = mobileController.text.trim();
    final email = emailController.text.trim();

    if (name.isEmpty || mobile.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }
    final nameRegex = RegExp(r'^[a-zA-Z\s]+$');
    if (!nameRegex.hasMatch(name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name should contain only letters and spaces")),
      );
      return;
    }

    // Mobile validation: 10-digit number starting with 6, 7, 8, or 9
    final mobileRegex = RegExp(r'^[6-9]\d{9}$');
    if (!mobileRegex.hasMatch(mobile)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please enter a valid 10-digit mobile number")),
      );
      return;
    }

    // Email validation: Standard email format
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid email address")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    // Navigate and pass data
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Register_Ref(
          name: name,
          mobile: mobile,
          email: email,
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        title: Text(
          "Refer & Earn",
          style: GoogleFonts.inriaSans(color: Colors.white),
        ),
        actions: [
          GestureDetector(
            onTap: () async {
              if (whatsappNumber == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("WhatsApp number not available")),
                );
                return;
              }

              final cleanNumber = whatsappNumber!.replaceAll("+", "");
              final message = Uri.encodeComponent("Hello, I need assistance.");
              final url = "https://wa.me/$cleanNumber?text=$message";

              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(
                  Uri.parse(url),
                  mode: LaunchMode.externalApplication,
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Could not open WhatsApp")),
                );
              }
            },
            child: GifView.asset(
              'assets/whatsapp.gif',
              height: 46.h,
              width: 46.h,
              frameRate: 30,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child:
            isLoading
                ? Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: GradientText(text: "Boost Your Income!")),
                      SizedBox(height: 10),
                      Center(
                        child: Text(
                          "Refer any chit you get 0.5% income!\nEX: 100000 x 0.5% = 500 rupees",
                          style: GoogleFonts.inriaSans(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: 25),
                      GradientContainer(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              GradientText(text: "Registration Form "),
                              SizedBox(height: 6),
                              Text(
                                "Join our team of professionals and\ngrow your career with Backbone Chitfunds.",
                                style: GoogleFonts.inriaSans(
                                  color: Colors.white60,
                                  fontSize: 13,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 16),
                              FlutterInputField(
                                controller: nameController,
                                inputType: TextInputType.text,
                                filled: true,
                                fillColor: AppColors().blackColor,
                                enableBorder: false,
                                verticalContentPadding: 8,
                                hintText: 'Name',
                                hintStyle: GoogleFonts.inriaSans(),
                              ),
                              SizedBox(height: 10),
                              FlutterInputField(
                                controller: mobileController,
                                inputType: TextInputType.phone,
                                filled: true,
                                fillColor: AppColors().blackColor,
                                enableBorder: false,
                                verticalContentPadding: 8,
                                hintText: 'Mobile NO',
                                hintStyle: GoogleFonts.inriaSans(),
                              ),
                              SizedBox(height: 10),
                              FlutterInputField(
                                controller: emailController,
                                inputType: TextInputType.emailAddress,
                                filled: true,
                                fillColor: AppColors().blackColor,
                                enableBorder: false,
                                verticalContentPadding: 8,
                                hintText: 'Mail ID',
                                hintStyle: GoogleFonts.inriaSans(),
                              ),
                              SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (_) => Ref()), // Replace with your screen
                                      );
                                    },
                                    child: GradientText(text: "already agent"),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10),
                              Padding(
                                padding: EdgeInsets.only(bottom: 20.w),
                                child: Material(
                                  borderRadius: BorderRadius.circular(50.r),
                                  child: GradientColoredButton(
                                    width: 300.w,
                                    height: 35.h,
                                    onTap: () async {
                                      final name = nameController.text.trim();
                                      final mobile = mobileController.text.trim();
                                      final email = emailController.text.trim();

                                      // Validation for empty fields
                                      if (name.isEmpty || mobile.isEmpty || email.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("Please fill all fields")),
                                        );
                                        return;
                                      }

                                      // Name validation: Only letters and spaces allowed
                                      final nameRegex = RegExp(r'^[a-zA-Z\s]+$');
                                      if (!nameRegex.hasMatch(name)) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("Name should contain only letters and spaces")),
                                        );
                                        return;
                                      }

                                      // Mobile validation: 10-digit number starting with 6, 7, 8, or 9
                                      final mobileRegex = RegExp(r'^[6-9]\d{9}$');
                                      if (!mobileRegex.hasMatch(mobile)) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("Please enter a valid 10-digit mobile number")),
                                        );
                                        return;
                                      }

                                      // Email validation: Standard email format
                                      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                                      if (!emailRegex.hasMatch(email)) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("Please enter a valid email address")),
                                        );
                                        return;
                                      }

                                      // Check login status after validation
                                      final prefs = await SharedPreferences.getInstance();
                                      final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

                                      if (isLoggedIn) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("You are already registered")),
                                        );
                                        return;
                                      }

                                      // Proceed with registration
                                      setState(() {
                                        isLoading = true;
                                      });

                                      await registerReferral();

                                      setState(() {
                                        isLoading = false;
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(15.r),
                                    child: FlutterCustomText(
                                      text: 'Register',
                                      color: AppColors().blackColor,
                                    ),
                                  ),
                                ),
                              ),

                            ],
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
