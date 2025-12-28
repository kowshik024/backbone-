import 'dart:io';

import 'package:backbone/Liveauction/Liveauction.dart';
import 'package:backbone/MyChit/myChit.dart';
import 'package:backbone/constant/app_colors.dart';
import 'package:backbone/constant/app_images.dart';
import 'package:backbone/login/bottom_navigation/history%202.dart';
import 'package:backbone/login/bottom_navigation/home_screen.dart';
import 'package:backbone/login/bottom_navigation/notification_screen.dart';
import 'package:backbone/login/bottom_navigation/passbook.dart';
import 'package:backbone/login/login_screen.dart';
import 'package:backbone/menu/profile.dart';
import 'package:backbone/menu/refer.dart';
import 'package:backbone/menu/settings.dart';
import 'package:backbone/menu/terms%20and%20condition.dart';
import 'package:backbone/menu/verification.dart';
import 'package:backbone/utils/action_button.dart';
import 'package:backbone/utils/gradient_container.dart';
import 'package:backbone/utils/gradient_icon.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:backbone/utils/image_card.dart';
import 'package:backbone/utils/svg_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gif_view/gif_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';

import 'ac.dart';

class Bottom_Navigation extends StatefulWidget {
  @override
  _Bottom_NavigationState createState() => _Bottom_NavigationState();
}

class _Bottom_NavigationState extends State<Bottom_Navigation> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> chitPlans = [
    {"title": "Profile", "icon": 'assets/menu1.svg'},

    {"title": "Settings", "icon": 'assets/menu3.svg'},
    {"title": "Ledger statement", "icon": 'assets/ledger.svg'},
    {"title": "PassBook", "icon": 'assets/mm.svg'},
    {"title": "Terms & Conditions", "icon": 'assets/menu4.svg'},
    {"title": "Refer & Earn", "icon": 'assets/menu5.svg'},
    {"title": "Complaint & Help", "icon": 'assets/menu6.svg'},
  ];

  final List<Map<String, dynamic>> page = [
    {"title": "Home"},
    {"title": "My Chits"},
    {"title": "Live Auction"},
    {"title": "History"}
  ];

  final List<Widget> _screens = [
    Home_Screen(),
    Mychit(),
    Liveauction(),
    ChitHistoryScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showLogoutDialog(BuildContext context) {
    showAdaptiveDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          content: GradientText(
            text: "Are you sure you want to log out?",
            fontSize: 15.sp,
          ),
          actions: [
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    height: 40.h,
                    width: 100.w,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: AppColors().gradients),
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: Center(
                      child: Text(
                        "No",
                        style: GoogleFonts.inriaSans(
                          fontSize: 18.sp,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                GestureDetector(
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('isLoggedIn', false);
                    await prefs.remove('customer_id');
                    await prefs.remove('cid');
                    await prefs.remove('profile_image_path');
                    await prefs.remove('customer_name');
                    await prefs.remove('customer_email');
                    await prefs.remove('customer_address');
                    await prefs.remove('customer_phone');
                    await prefs.remove('kycUploaded');


                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const Login_Screen()),
                          (route) => false,
                    );
                  },
                  child: GradientContainer(
                    height: 40.h,
                    width: 100.w,
                    child: GradientText(text: "Yes", fontSize: 18.sp),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _showContactOptions(
      BuildContext context, {
        required String phoneNumber,
        required String email,
        String? whatsappMessage,
      }) async {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.call),
            title: Text('Call'),
            onTap: () => _launchPhone(context, phoneNumber),
          ),
          ListTile(
            leading: Icon(Icons.chat),
            title: Text('WhatsApp'),
            onTap: () =>
                _launchWhatsApp(context, phoneNumber, whatsappMessage ?? ''),
          ),
          ListTile(
            leading: Icon(Icons.email),
            title: Text('Email'),
            onTap: () => _launchEmail(context, email),
          ),
        ],
      ),
    );
  }


  Future<void> _launchPhone(BuildContext context, String number) async {
    final Uri uri = Uri(scheme: 'tel', path: number);
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Could not launch dialer")));
  }

  Future<void> _launchWhatsApp(BuildContext context, String number, String message) async {
    final encoded = Uri.encodeComponent(message);
    final Uri waUri = Uri.parse(
        Platform.isIOS
            ? 'https://wa.me/$number?text=$encoded'
            : 'whatsapp://send?phone=$number&text=$encoded'
    );
    if (await canLaunchUrl(waUri)) {
      await launchUrl(waUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("WhatsApp not installed or could not launch")),
      );
    }
  }

  Future<void> _launchEmail(BuildContext context, String email) async {
    String? encodeQueryParameters(Map<String, String> params) {
      return params.entries
          .map((e) =>
      '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');
    }

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: encodeQueryParameters({
        'subject': 'Complaint & Help Request',
        'body': 'Hello Support Team,',
      }),
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not launch email app")),
      );
    }
  }




  Future<void> _makePhoneCall(BuildContext context, String phoneNumber) async {
    if (await Permission.phone.request().isGranted) {
      final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not launch dialer")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Phone call permission denied")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          page[_selectedIndex]['title'],
          style: GoogleFonts.inriaSans(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.white),
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        actions: [
          GestureDetector(
            onTap: () async {
              const String whatsappNumber = "+919629563424";
              final String message = "Hello, I need assistance.";
              final String cleanNumber = whatsappNumber.replaceAll(RegExp(r'[^0-9+]'), '');

              try {
                final String encodedMessage = Uri.encodeComponent(message);

                // Intent URI (tries to open app chooser if more than one WhatsApp)
                final Uri intentUri = Uri.parse(
                  "intent://send?phone=$cleanNumber&text=$encodedMessage#Intent;scheme=whatsapp;package=com.whatsapp;end",
                );

                if (await canLaunchUrl(intentUri)) {
                  await launchUrl(intentUri, mode: LaunchMode.externalApplication);
                } else {
                  // Fallback to wa.me
                  final Uri fallbackUri = Uri.parse(
                    "https://wa.me/${cleanNumber.replaceFirst('+', '')}?text=$encodedMessage",
                  );

                  if (await canLaunchUrl(fallbackUri)) {
                    await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("WhatsApp not available on this device."),
                      ),
                    );
                  }
                }
              } catch (e) {
                debugPrint("WhatsApp error: $e");
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("This feature is not available yet."),
                  ),
                );
              }
            },
            child: GifView.asset(
              'assets/whatsapp.gif',
              height: 46.h,
              width: 46.h,
              frameRate: 30,
              fit: BoxFit.contain,
            ),
          ),

          ActionButton(
            url: AppImages().bellIcon,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => Notification_Screen()));
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: AppColors().blackColor,
        child: Padding(
          padding: EdgeInsets.only(left: 16.w, top: 50.h),
          child: Column(
            children: [
              Row(
                children: [
                  GradientIcon(
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.arrow_back_ios, color: AppColors().whiteColor),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  GradientText(text: "Menu", fontSize: 16.sp),
                ],
              ),
              ListView.builder(
                itemCount: chitPlans.length,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () async {
                      const String? whatsappNumber = "+919629563424"; // Same as above
                      switch (chitPlans[index]['title']) {
                        case 'Profile':
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => profile()),
                          );
                          break;
                        case 'Verification':
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => VerificationScreen()),
                          );
                          break;
                        case 'Settings':
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => SettingsPage()),
                          );
                          break;
                        case 'Ledger statement':
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => PassBookPage()),
                          );
                          break;
                        case 'PassBook':
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => Ac_Details()),
                          );
                          break;
                        case 'Terms & Conditions':
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => Terms()),
                          );
                          break;
                        case 'Refer & Earn':
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => ReferAndEarnScreen()),
                          );
                          break;
                        case 'Complaint & Help':
                          _showContactOptions(context,
                            phoneNumber: whatsappNumber!, // your default phone
                            email: 'v.manikandan@backbonefinserv.com',
                            whatsappMessage: 'Hi, I need help with a complaint',
                          );
                          break;

                        default:
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Coming Soon...',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                      }
                    },
                    child: Container(
                      height: 60.h,
                      width: 251.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: Color(0xffDEAB3D))),
                      ),
                      child: ListTile(
                        leading: SvgImageCard(imageUrl: chitPlans[index]['icon']),
                        title: GradientText(text: chitPlans[index]["title"], fontSize: 14.sp),
                        trailing: GradientIcon(
                          child: Icon(Icons.arrow_forward_ios, size: 18.sp, color: Colors.white),
                        ),
                      ),
                    ),
                  );
                },
              ),
              Spacer(),
              GestureDetector(
                onTap: () {
                  _showLogoutDialog(context);
                },
                child: Row(
                  children: [
                    GradientIcon(child: Icon(Icons.logout, color: AppColors().whiteColor)),
                    SizedBox(width: 8.w),
                    GradientText(text: "Logout", fontSize: 16.sp),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.black,
      body: _screens[_selectedIndex],
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 16, right: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(30)),
          child: BottomNavigationBar(
            onTap: _onItemTapped,
            currentIndex: _selectedIndex,
            backgroundColor: Colors.black,
            selectedItemColor: AppColors().blackColor,
            unselectedItemColor: Colors.black,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            items: [
              BottomNavigationBarItem(
                icon: SvgImageCard(
                  imageUrl: AppImages().homeIcon,
                  height: 30.h,
                  width: 30.w,
                ),
                activeIcon: SvgImageCard(
                  imageUrl: AppImages().filledHomeIcon,
                  height: 30.h,
                  width: 30.w,
                ),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: SvgImageCard(
                  imageUrl: AppImages().chitsIcon,
                  height: 30.h,
                  width: 30.w,
                ),
                activeIcon: SvgImageCard(
                  imageUrl: AppImages().filledChitsIcon,
                  height: 30.h,
                  width: 30.w,
                ),
                label: 'My Chits',
              ),
              BottomNavigationBarItem(
                tooltip: 'Live Auction', // Corrected tooltip
                icon: SvgImageCard(
                  imageUrl: AppImages().autionIcon, // Note: 'aution' typo
                  height: 30.h,
                  width: 30.w,
                ),
                activeIcon: SvgImageCard(
                  imageUrl: AppImages().filledAutionIcon, // Note: 'aution' typo
                  height: 30.h,
                  width: 30.w,
                ),
                label: 'Live Auction',
              ),
              BottomNavigationBarItem(
                icon: SvgImageCard(
                  imageUrl: AppImages().historyIcon,
                  height: 30.h,
                  width: 30.w,
                ),
                activeIcon: SvgImageCard(
                  imageUrl: AppImages().filledHistoryIcon,
                  height: 30.h,
                  width: 30.w,
                ),
                label: 'History',
              ),
            ],
          ),
        ),
      ),
    );
  }
}