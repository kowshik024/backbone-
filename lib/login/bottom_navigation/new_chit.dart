import 'dart:convert';
import 'package:backbone/constant/app_images.dart';
import 'package:backbone/login/bottom_navigation/notification_screen.dart';
import 'package:backbone/utils/action_button.dart';
import 'package:backbone/utils/gradient_container.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class New_Chits extends StatefulWidget {
  const New_Chits({super.key});

  @override
  State<New_Chits> createState() => _New_ChitsState();
}

class _New_ChitsState extends State<New_Chits> {
  List<Map<String, dynamic>> chitPlans = [];

  @override
  void initState() {
    super.initState();
    fetchChitPlans();
  }

  Future<void> fetchChitPlans() async {
    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    try {
      final response = await http.post(
        url,
        body: {
          'type': '1115',
          'cus_id': '108',
          'cid': '98387658',
          'lt': '1234',
          'ln': '1234',
          'device_id': '1234',
          'token': '12344',
          'tok': '1234',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['error'] == false && data['available_chits'] != null) {
          List<Map<String, dynamic>> tempList = [];

          for (var chit in data['available_chits']) {
            tempList.add({
              'name': chit['name'],
              'members': chit['total_required'],
              'remaining': chit['bal_sub'],
              'start_date': chit['start_date'],
            });
          }

          setState(() {
            chitPlans = tempList;
          });
        } else {
          showSnack(data['error_msg'] ?? 'No chits found');
        }
      } else {
        showSnack("Server error: ${response.statusCode}");
      }
    } catch (e) {
      showSnack("Something went wrong: $e");
    }
  }

  void showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 22.sp),
        ),
        title: Text(
          "New Chits",
          style: GoogleFonts.inriaSans(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        // actions: [
        //   ActionButton(
        //     url: AppImages().bellIcon,
        //     onTap: () {
        //       Navigator.push(
        //         context,
        //         MaterialPageRoute(builder: (context) => const Notification_Screen()),
        //       );
        //     },
        //   ),
        // ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Table Header
            Container(
              height: 50.h,
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              width: double.infinity,
              child: GradientContainer(
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Center(child: GradientText(text: "Chit Name", fontSize: 14.sp)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Center(child: GradientText(text: "Members", fontSize: 14.sp)),
                    ),
                    Expanded(
                      flex: 3,
                      child: Center(child: GradientText(text: "Remaining", fontSize: 14.sp)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Icon(Icons.call, color: Colors.greenAccent),
                    ),
                  ],
                ),
              ),
            ),

            // Table Data
            Expanded(
              child: chitPlans.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                itemCount: chitPlans.length,
                itemBuilder: (context, index) {
                  final chit = chitPlans[index];
                  return Container(
                    height: 60.h,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.white, width: 0.8.w),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Center(
                            child: Text(
                              chit['name'].toString(),
                              style: GoogleFonts.inriaSans(
                                fontSize: 14.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Center(
                            child: Text(
                              chit['members'].toString(),
                              style: GoogleFonts.inriaSans(
                                fontSize: 14.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Center(
                            child: Text(
                              chit['remaining'].toString(),
                              style: GoogleFonts.inriaSans(
                                fontSize: 14.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: IconButton(
                            onPressed: () async {
                              final Uri phoneUri = Uri(
                                scheme: 'tel',
                                path: '+919629563424',
                              );
                              if (await canLaunchUrl(phoneUri)) {
                                await launchUrl(phoneUri);
                              } else {
                                showSnack("Could not open dialer");
                              }
                            },
                            icon: Icon(Icons.add_ic_call_outlined,
                                color: Colors.white, size: 20.sp),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
