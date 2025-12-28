import 'package:backbone/login/bottom_navigation/bottom_navigation_screen.dart';
import 'package:backbone/login/bottom_navigation/history%202.dart';
import 'package:backbone/login/splash_screen.dart';
import 'package:backbone/login/walkthrough_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Liveauction/LiveScreen.dart';
import 'Liveauction/Liveauction.dart';
import 'Liveauction/SealingAuction.dart';
import 'MyChit/myChit.dart';
import 'login/bottom_navigation/chit_plans.dart';
import 'login/bottom_navigation/ff.dart';
import 'login/bottom_navigation/home_screen.dart';
import 'login/bottom_navigation/new_chit.dart';
import 'login/bottom_navigation/notification_screen.dart';
import 'login/forget_otp.dart';
import 'login/login_screen.dart';
import 'login/otp.dart';
import 'login/otp_screen.dart';
import 'menu/profile.dart';
import 'menu/refer.dart';
import 'menu/register.dart';
import 'menu/verification.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Flutter Demo',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          ),
          home: isLoggedIn ? Bottom_Navigation() : SplashScreen(),
        );
      },
    );
  }
}