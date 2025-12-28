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

class My_Chit_Plans extends StatefulWidget {
  const My_Chit_Plans({super.key});

  @override
  State<My_Chit_Plans> createState() => _My_Chit_PlansState();
}

class _My_Chit_PlansState extends State<My_Chit_Plans> {
  List<Map<String, dynamic>> chitPlans = [];

  @override
  void initState() {
    super.initState();
    getChitsList();
  }

  void getChitsList() async {
    Uri url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    try {
      final response = await http.post(
        url,
        body: {
          'type': '1109',
          'cid': '98387658',
          'cus_id': '36',
          'lt': '123',
          'ln': '123',
          'device_id': '123',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final List chitList = [];
        for (int i = 0; i < data["name"].length; i++) {
          chitList.add({
            "name": data["name"][i],
            "members": data["members"][i],
            "months": data["month"][i],
            "amount": data["values"][i],
            "ins_amount": data["ins_amount"][i], // EMI
          });
        }

        setState(() {
          chitPlans = List<Map<String, dynamic>>.from(chitList);
        });
      } else {
        debugPrint('Server error: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Server error: ${response.statusCode}')),
        );
      }
    } catch (error) {
      debugPrint('Error in fetching: $error');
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
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20.sp),
        ),
        title: Text(
          "Chit Plans",
          style: GoogleFonts.inriaSans(
            fontSize: 20.sp,
            color: Colors.white,
            fontWeight: FontWeight.w400,
          ),
        ),
        // actions: [
        //   ActionButton(
        //     url: AppImages().bellIcon,
        //     onTap: () {
        //       Navigator.push(
        //         context,
        //         MaterialPageRoute(builder: (context) => Notification_Screen()),
        //       );
        //     },
        //   ),
        // ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header Row
            Container(
              height: 50.h,
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: GradientContainer(
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Center(
                        child: GradientText(text: "Chit Value", fontSize: 14.sp),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Center(
                        child: GradientText(text: "Members", fontSize: 14.sp),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Center(
                        child: GradientText(text: "Months", fontSize: 14.sp),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Center(
                        child: GradientText(text: "EMI", fontSize: 14.sp),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Data Rows
            Expanded(
              child: chitPlans.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                itemCount: chitPlans.length,
                itemBuilder: (context, index) {
                  final chit = chitPlans[index];
                  return Container(
                    height: 60.h,
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Color(0xffADADAD),
                          width: 1.w,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Center(
                            child: Text(
                              chit["name"]?.toString() ?? '',
                              style: GoogleFonts.inriaSans(
                                fontSize: 14.sp,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Center(
                            child: Text(
                              chit["members"]?.toString() ?? '',
                              style: GoogleFonts.inriaSans(
                                fontSize: 14.sp,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Center(
                            child: Text(
                              chit["months"]?.toString() ?? '',
                              style: GoogleFonts.inriaSans(
                                fontSize: 14.sp,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Center(
                            child: Text(
                              "₹${chit["ins_amount"].toString()}",
                              style: GoogleFonts.inriaSans(
                                fontSize: 14.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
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
