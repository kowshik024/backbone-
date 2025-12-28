import 'dart:convert';
import 'package:backbone/constant/app_colors.dart';
import 'package:backbone/constant/app_images.dart';
import 'package:backbone/login/bottom_navigation/chit_plans.dart';
import 'package:backbone/login/bottom_navigation/new_chit.dart';
import 'package:backbone/login/bottom_navigation/notification_screen.dart';
import 'package:backbone/login/bottom_navigation/vidplayer.dart';
import 'package:backbone/login/login_screen.dart';
import 'package:backbone/login/space/space.dart';
import 'package:backbone/utils/action_button.dart';
import 'package:backbone/utils/flutter_custom_text.dart';
import 'package:backbone/utils/flutter_input_field.dart';
import 'package:backbone/utils/gradient_border_color.dart';
import 'package:backbone/utils/gradient_coloured_button.dart';
import 'package:backbone/utils/gradient_container.dart';
import 'package:backbone/utils/gradient_icon.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:backbone/utils/image_card.dart';
import 'package:backbone/utils/svg_image.dart';
import 'package:flutter/material.dart';
import 'package:gif_view/gif_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import '../../services/api_services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:flutter/material.dart';
class Home_Screen extends StatefulWidget {
  const Home_Screen({super.key});

  @override
  State<Home_Screen> createState() => _Home_ScreenState();
}

class _Home_ScreenState extends State<Home_Screen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  var chosenvalue;
  List<Chit> chitList = [];
  List<String> numberList = [];
  VideoPlayerController? _controller;
  String videoUrl = '';
  bool isVideoInitialized = false;

  bool showResults = false;

// For result display
  String? resultInvestment;
  String? resultEMI;
  String? resultMonth;
  int? resultMembers;
  TextEditingController monthController = TextEditingController();
  TextEditingController emiController = TextEditingController();
  List<dynamic> values=[];
  List<dynamic> months = [];
  List<dynamic> members = [];
  List<dynamic> instamt = [];

   // Keep state alive during navigation

  void _dropdownCallback(String? value) {
    setState(() {
      chosenvalue = value;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchchit();
    initializeVideo();
  }

  // Initialize video by checking SharedPreferences first, then API if needed
  Future<void> initializeVideo() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedUrl = prefs.getString('cached_video_url');

    if (cachedUrl != null && cachedUrl.isNotEmpty) {
      videoUrl = cachedUrl;
      _initializeVideoPlayer();
    } else {
      await fetchVideo();
    }
  }

  // Initialize the video player with the video URL
  void _initializeVideoPlayer() {
    debugPrint("Error initializing video: $isVideoInitialized");
    if (videoUrl.isNotEmpty && _controller == null) {
      _controller = VideoPlayerController.network(videoUrl)
        ..initialize().then((_) {
          setState(() {
            isVideoInitialized = true;
          });
          _controller!.play();
          _controller!.setLooping(true);
          debugPrint("Error initializing video: $isVideoInitialized");
        }).catchError((error) {
          debugPrint("Error initializing video: $error");
          setState(() {
            isVideoInitialized = false;
          });
        });
    }
  }

  // Fetch video from API and save to SharedPreferences
  Future<void> fetchVideo() async {
    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    final response = await http.post(
      url,
      body: {
        'type': '1005',
        'led_id': '11',
        'cid': '98387658',
        'lt': '1234',
        'ln': '1234',
        'device_id': '1234',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      debugPrint("Responsee: $data");

      final List slides = data['slides'] ?? [];
      if (slides.isNotEmpty) {
        videoUrl = slides.first;

        // Save video URL to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_video_url', videoUrl);

        _initializeVideoPlayer();
      } else {
        debugPrint("No slides found in response");
        setState(() {
          isVideoInitialized = false;
        });
      }
    } else {
      debugPrint("Failed to load data: ${response.statusCode}");
      setState(() {
        isVideoInitialized = false;
      });
    }
  }

  // Fetch chit data from API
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
        chitList = [];
        numberList = [];

        // Process API response
        instamt = data['ins_amount'] ?? [];
        values = data['values'] ?? [];
        months = data['month'] ?? [];
        members = data['members'] ?? [];

        // Ensure all lists have the same length to avoid index errors
        int length = values.length;
        if (months.length == length && members.length == length) {
          for (int i = 0; i < length; i++) {
            chitList.add(Chit(
              value: values[i].toString(),
              month: months[i].toString(),
              members: members[i].toString(),
            ));
          }
        }

        // Populate numberList for dropdown
        numberList = chitList.map((chit) => chit.value).toList();
        chosenvalue = null;
      });
    } else {
      debugPrint("Failed to load data: ${response.statusCode}");
      setState(() {
        chitList = [];
        numberList = [];
        chosenvalue = null;
      });
    }
  }

  // Find selected chit's month and members
  Chit? getSelectedChit() {
    if (chosenvalue != null) {
      return chitList.firstWhere(
            (chit) => chit.value == chosenvalue,
        orElse: () => Chit(value: '', month: '', members: ''),
      );
    }
    return null;
  }

  bool showChitList = false;

  @override
  void dispose() {
   // _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final selectedChit = getSelectedChit();

    return Scaffold(
      backgroundColor: AppColors().blackColor,
      body: SafeArea(
        child: Container(
          padding: context.horizontalPadding,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GradientText(
                  text: 'Welcome to',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w400,
                ),
                GradientText(
                  text: 'Backbone Chit Funds!',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
                context.verticalSpacing(10.h),
                SizedBox(height: 25.h),
                // ClipRRect(
                //   borderRadius: BorderRadius.circular(10),
                //   child: YouTubeVideoPlayer(), // This is your custom player widget
                // ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: isVideoInitialized && _controller != null && _controller!.value.isInitialized
                      ? AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio,
                    child: VideoPlayer(_controller!),
                  )
                      : Container(
                    width: 328.w,
                    height: 185.h,
                    color: Colors.black,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        width: 140.w,
                        height: 36.h,
                        child: GradientBorderedButton(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => My_Chit_Plans(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(50.r),
                          isStack: true,
                          child: GradientText(
                            text: "Chit Schemes",
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: SizedBox(
                        width: 160.w,
                        height: 36.h,
                        child: GradientBorderedButton(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => New_Chits(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(50.r),
                          isStack: true,
                          child: GradientText(
                            text: "New Chit Availability",
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                context.verticalSpacing(10.h),
                GradientContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GradientText(
                        text: 'Chit Scheme Analyzer',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                      ),
                      context.verticalSpacing(10.h),
                      IntrinsicHeight(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Expanded(
                              child: SizedBox(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GradientText(
                                      text: 'Chit Value ₹',
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    context.verticalSpacing(2.h),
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
                                            "Ex: 1,00,000",
                                            style: TextStyle(color: Colors.grey),
                                          ),
                                          style: TextStyle(color: Colors.white),
                                          dropdownColor: Colors.black,
                                          value: chosenvalue != null && numberList.contains(chosenvalue) ? chosenvalue : null,
                                          items: numberList.map((String value) {
                                            return DropdownMenuItem<String>(
                                              value: value,
                                              child: Text(value),
                                            );
                                          }).toList(),
                                          onChanged: (String? newvalue) {
                                            setState(() {
                                              chosenvalue = newvalue;
                                              int index = numberList.indexOf(newvalue ?? "");
                                              if (index != -1) {
                                                monthController.text = months[index].toString();
                                                emiController.text = instamt[index].toString();
                                              } else {
                                                emiController.clear();
                                                monthController.clear();
                                              }
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            context.horizontalSpacing(16.w),
                            SizedBox(
                              width: 127.w,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GradientText(
                                    text: 'Month',
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  context.verticalSpacing(2.h),
                                  FlutterInputField(
                                    controller: monthController,
                                    inputType: TextInputType.number,
                                    filled: true,
                                    fillColor: AppColors().blackColor,
                                    enableBorder: false,
                                    verticalContentPadding: 10.h,
                                    hintText: 'Ex:12',
                                    hintStyle: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      context.verticalSpacing(6.h),
                      IntrinsicHeight(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Expanded(
                              child: SizedBox(
                                width: 160.w,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GradientText(
                                      text: 'EMI ₹',
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    context.verticalSpacing(2.h),
                                    Container(
                                      width: 160.w,
                                      child: FlutterInputField(
                                        controller: emiController,
                                        inputType: TextInputType.number,
                                        filled: true,
                                        fillColor: AppColors().blackColor,
                                        enableBorder: false,
                                        verticalContentPadding: 10.h,
                                        hintText: 'Ex: 5000',
                                        hintStyle: TextStyle(color: Colors.grey),
                                        maxLength: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            context.horizontalSpacing(16.w),
                            Padding(
                              padding: const EdgeInsets.only(right: 41),
                              child: GifView.asset(
                                'assets/homescreen.gif',
                                height: 80.h,
                                width: 80.w,
                                frameRate: 30,
                              ),
                            ),
                          ],
                        ),
                      ),

                      context.verticalSpacing(10.h),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: FlutterCustomText(
                              text: 'Note :\nEnter Values In Multiples of Lakhs In Investment',
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Material(
                            borderRadius: BorderRadius.circular(50.r),
                            child: GradientColoredButton(
                              height: 40.h,
                              width: 130.w,
                              onTap: () {
                                if (chosenvalue != null && numberList.contains(chosenvalue!)) {
                                  int index = numberList.indexOf(chosenvalue!);

                                  setState(() {
                                    // Set the result values
                                    resultInvestment = chosenvalue;
                                    resultEMI = instamt[index].toString();
                                    resultMonth = months[index].toString();
                                    resultMembers = members[index];

                                    // Show the results container
                                    showResults= true;
                                    showChitList = true;
                                  });
                                } else {
                                  setState(() {
                                    showChitList = false;
                                  });
                                }
                              },
                              borderRadius: BorderRadius.circular(50.r),
                              child: FlutterCustomText(
                                text: 'Enter',
                                color: AppColors().blackColor,
                              ),
                            ),
                          ),

                          // Material(
                          //   borderRadius: BorderRadius.circular(50.r),
                          //   child: GradientColoredButton(
                          //     height: 40.h,
                          //     width: 130.w,
                          //     onTap: () {
                          //       if (chosenvalue != null && numberList.contains(chosenvalue!)) {
                          //         setState(() {
                          //           showChitList = true;
                          //         });
                          //       } else {
                          //         setState(() {
                          //           showChitList = false;
                          //         });
                          //       }
                          //     },
                          //     borderRadius: BorderRadius.circular(50.r),
                          //
                          //     child: FlutterCustomText(
                          //       text: 'Enter',
                          //       color: AppColors().blackColor,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      if (showResults) ...[

                        Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(top: 20.h),
                          padding: EdgeInsets.all(16.r),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: Colors.amberAccent.shade100, width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: GradientText(
                                  text: 'Calculation Results',
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  border: Border.all(color: Colors.amberAccent.shade100, width: 1),
                                ),
                                width: double.infinity,
                                margin: EdgeInsets.only(top: 10.h),
                                padding: EdgeInsets.all(16.r),
                                child: Column(
                                  children: [
                                    _buildResultRow('Total Investment', '₹$resultInvestment'),
                                    _buildResultRow('Monthly EMI', '₹$resultEMI'),
                                    _buildResultRow('Months', '$resultMonth'),
                                    _buildResultRow('Total Members', '$resultMembers'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ]
                    ],
                  ),
                ),


                // if (showChitList && selectedChit != null && selectedChit.value.isNotEmpty)
                //   Container(
                //     margin: EdgeInsets.only(top: 15.h),
                //     padding: EdgeInsets.all(12.r),
                //     decoration: BoxDecoration(
                //       color: Colors.white10,
                //       borderRadius: BorderRadius.circular(10.r),
                //     ),
                //     height: 70.h,
                //     child: ListTile(
                //       title: Text(
                //         "Chosen Chit: ₹${selectedChit.value}",
                //         style: TextStyle(color: Colors.white),
                //       ),
                //       subtitle: Row(
                //         children: [
                //           Text(
                //             "Month: ${selectedChit.month}",
                //             style: TextStyle(color: Colors.grey),
                //           ),
                //           SizedBox(width: 25.w),
                //           Text(
                //             "Members: ${selectedChit.members}",
                //             style: TextStyle(color: Colors.grey),
                //           ),
                //         ],
                //       ),
                //     ),
                //   ),
                // context.verticalSpacing(15.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
Widget _buildResultRow(String label, String value) {
  print(value);
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      GradientText(
        text: label,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
      ),
      Text(
        value,
        style: GoogleFonts.inriaSans(
          fontSize: 14.sp,
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
      ),
    ],
  );
}

// Data model for chit
class Chit {
  final String value;
  final String month;
  final String members;

  Chit({required this.value, required this.month, required this.members});
}

class Chitlist {
  // Placeholder for Chitlist implementation
}