import 'dart:convert';
import 'package:backbone/menu/referresult.dart';
import 'package:backbone/utils/gradient_container.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../constant/app_colors.dart';
import '../constant/app_images.dart';
import '../login/bottom_navigation/notification_screen.dart';
import '../utils/action_button.dart';
import '../utils/flutter_custom_text.dart';
import '../utils/flutter_input_field.dart';
import '../utils/gradient_coloured_button.dart';

class Register_Ref extends StatefulWidget {
  final String name;
  final String mobile;
  final String email;

  const Register_Ref({
    Key? key,
    required this.name,
    required this.mobile,
    required this.email,
  }) : super(key: key);

  @override
  _Register_RefState createState() => _Register_RefState();
}

class _Register_RefState extends State<Register_Ref> {
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final remarksController = TextEditingController();

  String? chosenvalue;
  bool isLoading = false;
  List<String> numberList = [];
  List<dynamic> values = [];

  @override
  void initState() {
    super.initState();
    fetchchit();
  }

  Future<void> fetchchit() async {
    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    final response = await http.post(
      url,
      body: {
        'type': '1109',
        'cid': '98387658',
        'cus_id': '36',
        'lt': '123',
        'ln': '123',
        'device_id': '1234',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      debugPrint("Responsee: $data");

      setState(() {
        // Clear previous data
        numberList = [];
        values = data['values'] ?? [];

        // Populate numberList for dropdown
        numberList = values.map((value) => value.toString()).toList();
        chosenvalue = null;
      });
    } else {
      debugPrint("Failed to load data: ${response.statusCode}");
      setState(() {
        numberList = [];
        chosenvalue = null;
      });
    }
  }

  Future<void> submitReferral() async {
    final name = nameController.text.trim();
    final mobile = mobileController.text.trim();
    final email = emailController.text.trim();
    final remarks = remarksController.text.trim();
    final scheme = chosenvalue;

    // Validation for required fields
    if (name.isEmpty || mobile.isEmpty || email.isEmpty || scheme == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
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

    setState(() {
      isLoading = true;
    });

    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');

    try {
      final response = await http.post(
        url,
        body: {
          'type': '1120',
          'cid': '98387658',
          'lt': '123',
          'ln': '123',
          'device_id': '123',
          'token': '123',
          'tok': '123',
          'cus_name': name,
          'cname': widget.name,
          'email': widget.email,
          'mobile': widget.mobile,
          'cmobile': mobile,
          'cemail': email,
          'gl_value': scheme,
          'remarks': remarks,
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Referral submitted successfully")),
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => referresult()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to submit referral")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        title: Text(
          "Refer & Earn",
          style: GoogleFonts.inriaSans(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
                children: [
            Center(child: GradientText(text: "Boost Your Income!")),
        SizedBox(height: 10),
        Center(
          child: Text(
            "Refer any chit you get 0.5% income!\nEX: 100000 x 0.5% = 500 rupees",
            style: GoogleFonts.inriaSans(
              color: Colors.white70,
              fontSize: 14,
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
                GradientText(
                  text: "Who You Refer? ",
                  fontSize: 20,
                ),
                SizedBox(height: 6),
                Text(
                  "Fill in the Details Below",
                  style: GoogleFonts.inriaSans(
                    fontSize: 13,
                    color: Colors.white,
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
                Container(
                  padding: EdgeInsets.all(1.r),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.r),
                    gradient: LinearGradient(
                      colors: AppColors().gradients,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.all(2.r),
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        filled: true,
                        fillColor: AppColors().blackColor,
                      ),
                      hint: Text(
                        "Select a chit value",
                        style: GoogleFonts.inriaSans(
                          color: Colors.white38,
                        ),
                      ),
                      style: TextStyle(color: Colors.white),
                      dropdownColor: Colors.black,
                      value: chosenvalue,
                      items: numberList.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (String? newvalue) {
                        setState(() {
                          chosenvalue = newvalue;
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(height: 10),
                FlutterInputField(
                  controller: remarksController,
                  inputType: TextInputType.text,
                  filled: true,
                  fillColor: AppColors().blackColor,
                  enableBorder: false,
                  verticalContentPadding: 8,
                  hintText: 'Remarks\nEx: Friend from work',
                  hintStyle: GoogleFonts.inriaSans(),
                  maxLines: 3,
                ),
                SizedBox(height: 10),
                Padding(
                  padding: EdgeInsets.only(bottom: 20.w),
                  child: Material(
                    borderRadius: BorderRadius.circular(50.r),
                    child: GradientColoredButton(
                      width: 300.w,
                      height: 35.h,
                      onTap: submitReferral,
                      borderRadius: BorderRadius.circular(15.r),
                      child: FlutterCustomText(
                        text: 'Submit',
                        color: AppColors().blackColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )],
        ),
      ),
    ),
    );
  }
}