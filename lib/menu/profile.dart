import 'dart:convert';
import 'dart:io';

import 'package:backbone/menu/update.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gif_view/gif_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

import '../constant/app_colors.dart';
import '../login/bottom_navigation/bottom_navigation_screen.dart';
import '../utils/flutter_custom_text.dart';
import '../utils/flutter_input_field.dart';
import '../utils/gradient_coloured_button.dart';

class profile extends StatefulWidget {
  @override
  _PersonalDetailScreenState createState() => _PersonalDetailScreenState();
}

class _PersonalDetailScreenState extends State<profile> {
  late TextEditingController nameController;
  late TextEditingController idController;
  late TextEditingController mobileController;
  late TextEditingController emailController;
  late TextEditingController addressController;

  File? _image;
  String? whatsappNumber = "+919944000954"; // Fallback

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    idController = TextEditingController();
    mobileController = TextEditingController();
    emailController = TextEditingController();
    addressController = TextEditingController();
    getUserProfile();
  }

  Future<void> getUserProfile() async {
    final uri = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    final prefs = await SharedPreferences.getInstance();
    final response = await http.post(
      uri,
      body: {
        'type': '1047',
        'cus_id': prefs.getString('customer_id'),
        'cid': '98387658',
        'lt': '145',
        'ln': '145',
        'device_id': '12',
        'token': '123',
        'tok': '123',
      },
    );

    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      // Check if User Details exist and populate the fields
      if (result.containsKey('User Details') && result['User Details'] != null) {
        final userDetails = result['User Details'];
        setState(() {
          nameController.text = userDetails['name'] ?? '';
          idController.text = userDetails['User_id'].toString();
          mobileController.text = userDetails['mobile'] ?? '';
          emailController.text = userDetails['email'] ?? '';
          addressController.text = userDetails['address'] ?? '';
        });
      }
      // Show error message if present
      if (result['error'] == true && result['error_msg'] != null) {

      }
    } else {
      showError("Server error: ${response.statusCode}");
    }

    // Load saved image path from SharedPreferences

    final imagePath = prefs.getString('profile_image_path');
    if (imagePath != null && File(imagePath).existsSync()) {
      setState(() {
        _image = File(imagePath);
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      File selectedImage = File(pickedFile.path);
      SharedPreferences prefs = await SharedPreferences.getInstance();

      setState(() {
        _image = selectedImage;
      });

      await prefs.setString('profile_image_path', pickedFile.path);
    }
  }

  Future<void> updateProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? deviceId = prefs.getString('device_id') ?? "12";
    final String? token = prefs.getString('token') ?? "123";
    final String? customerId = prefs.getString('customer_id') ?? "";
    final String? cid = prefs.getString('cid') ?? "98387658";

    final uri = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    var request = http.MultipartRequest('POST', uri);

    request.fields['type'] = '1053';
    request.fields['cus_id'] = customerId!;
    request.fields['cid'] = cid!;
    request.fields['lt'] = '145';
    request.fields['ln'] = '145';
    request.fields['device_id'] = deviceId!;
    request.fields['token'] = token!;
    request.fields['tok'] = '123';
    request.fields['name'] = nameController.text;
    request.fields['mobile'] = mobileController.text;
    request.fields['address'] = addressController.text;
    request.fields['email'] = emailController.text;
    request.fields['user_id'] = customerId;

    if (_image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    }

    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['error'] == false) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => RegistrationSuccessPage()),
          );
        } else {
          showError(result['error_msg']);
        }
      } else {
        showError("Server error: ${response.statusCode}");
      }
    } catch (e) {
      showError("Something went wrong. Please try again.");
    }
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('Profile', style: GoogleFonts.inriaSans(color: Colors.white)),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        actions: [
          GestureDetector(
            onTap: () async {
              final cleanNumber = whatsappNumber!.replaceAll("+", "");
              final message = Uri.encodeComponent("Hello, I need assistance.");
              final url = "https://wa.me/$cleanNumber?text=$message";

              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
              } else {
                showError("Could not open WhatsApp");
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
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 100.h,
                        width: 100.h,
                        padding: EdgeInsets.all(5.r),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: AppColors().gradients),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey),
                        ),
                        child: Container(
                          decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                          child: _image == null
                              ? Icon(Icons.person, size: 40, color: Colors.grey)
                              : ClipOval(
                            child: Image.file(
                              _image!,
                              fit: BoxFit.cover,
                              width: 130.w,
                              height: 130.h,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Floating Edit Icon (cleaner design)
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          height: 26,
                          width: 26,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade300, width: 1),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 3,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.edit,
                            size: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),



              SizedBox(height: 20.h),

              buildLabel("Name:"),
              buildInput(nameController, "Enter Your name"),
              buildLabel("User ID:"),
              buildInput(idController, "Enter Your user ID", readOnly: true),
              buildLabel("Mobile NO:"),
              buildInput(mobileController, "Enter Your Mobile No"),
              buildLabel("Mail ID:"),
              buildInput(emailController, "Enter Your Email ID"),
              buildLabel("Address:"),
              buildInput(addressController, "Enter Your Address", maxLines: 2),

              SizedBox(height: 20.h),
              Center(
                child: SizedBox(
                  height: 45.h,
                  width: 200.w,
                  child: GradientColoredButton(
                    onTap: updateProfile,
                    child: FlutterCustomText(text: 'Update', color: AppColors().blackColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(top: 10.h, left: 10.w),
      child: GradientText(text: label, fontSize: 14.sp),
    );
  }

  Widget buildInput(TextEditingController controller, String hint,
      {bool readOnly = false, int maxLines = 1}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      child: FlutterInputField(
        controller: controller,
        inputType: TextInputType.text,
        filled: true,
        readOnly: readOnly,
        maxLines: maxLines,
        fillColor: AppColors().blackColor,
        enableBorder: false,
        verticalContentPadding: 10.h,
        hintText: hint,
        hintStyle: GoogleFonts.inriaSans(),
      ),
    );
  }
}

class RegistrationSuccessPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Bottom_Navigation()),
      );
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified, color: Colors.green, size: 120),
            SizedBox(height: 20),
            GradientText(text: "Updated Successfully", fontSize: 30),
          ],
        ),
      ),
    );
  }
}