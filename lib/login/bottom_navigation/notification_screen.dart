import 'dart:convert';
import 'package:backbone/constant/app_colors.dart';
import 'package:backbone/utils/flutter_custom_text.dart';
import 'package:backbone/utils/gradient_container.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gif_view/gif_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Notification_Screen extends StatefulWidget {
  const Notification_Screen({super.key});

  @override
  State<Notification_Screen> createState() => _Notification_ScreenState();
}

class _Notification_ScreenState extends State<Notification_Screen>
    with SingleTickerProviderStateMixin {
  List<Map<String, String>> officialNotifications = [];
  List<Map<String, String>> paymentNotifications = [];
  bool isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final cusid = prefs.getString('customer_id') ?? '';

      // Official notifications
      final officialResp = await http.post(
        Uri.parse("https://chitsoft.in/wapp/api/m_api/"),
        body: {
          'type': '1105',
          'cid': '98387658',
          'device_id': '1234',
          'lt': '1234',
          'ln': '1234',
          'cus_id': cusid,
        },
      );
      // Payment notifications
      final paymentResp = await http.post(
        Uri.parse("https://chitsoft.in/wapp/api/m_api/"),
        body: {
          'type': '1112',
          'cid': '98387658',
          'device_id': '1234',
          'lt': '1234',
          'ln': '1234',
          'cus_id': cusid,
          'token': '12344',
          'tok': '1234',
        },
      );

      if (officialResp.statusCode == 200 && paymentResp.statusCode == 200) {
        final officialData = json.decode(officialResp.body);
        final paymentData = json.decode(paymentResp.body);

        officialNotifications = (officialData['notifications'] as List<dynamic>?)
            ?.map((item) => {
          'title': item['title']?.toString() ?? '',
          'description': item['description']?.toString() ?? '',
          'time': item['time']?.toString() ?? '',
        })
            .toList() ??
            [];

        paymentNotifications = (paymentData['Payment'] as List<dynamic>?)
            ?.map((item) => {
          'chit_value': item['Chit Value']?.toString() ?? '',
          'message': item['Message']?.toString() ?? '',
          'status': item['status']?.toString() ?? '',
        })
            .toList() ??
            [];
      }
    } catch (e) {
      debugPrint("Fetch error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors().blackColor,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 24.sp),
          ),
          title: Text(
            "Notification",
            style: GoogleFonts.inriaSans(color: Colors.white, fontSize: 20.sp),
          ),
          backgroundColor: AppColors().blackColor,
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(50.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h),
              child: GradientContainer(
                vertPadding: 0,
                horPadding: 0,
                borderRadius: BorderRadius.circular(50.r),
                child: TabBar(
                  controller: _tabController,
                  unselectedLabelStyle: GoogleFonts.inriaSans(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                  labelStyle: GoogleFonts.inriaSans(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  indicator: BoxDecoration(
                    gradient: LinearGradient(colors: AppColors().gradients),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  indicatorColor: Colors.transparent,
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  tabs: const [
                    Tab(text: 'Official Notification'),
                    Tab(text: 'Payment Notification'),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : SafeArea(
          child: Column(
            children: [
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    NotificationList(notifications: officialNotifications),
                    PaymentNotificationList(notifications: paymentNotifications),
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

class NotificationList extends StatelessWidget {
  final List<Map<String, String>> notifications;
  const NotificationList({super.key, required this.notifications});

  @override
  Widget build(BuildContext context) {
    if (notifications.isEmpty) {
      return Center(
        child: FlutterCustomText(
          text: "No notifications found.",
          color: Colors.white,
          fontSize: 14.sp,
        ),
      );
    }
    return ListView.builder(
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final n = notifications[index];
        return Padding(
          padding: EdgeInsets.all(8.0),
          child: Container(
            height: 120.h,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xffDEAB3D))),
            ),
            child: ListTile(
              leading: GifView.asset('assets/bell.gif', height: 60.h, width: 60.h, frameRate: 30),
              title: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GradientText(text: n['title']!, fontSize: 15.sp, fontWeight: FontWeight.bold),
                    Text(n['time']!, style: GoogleFonts.inriaSans(color: Colors.white, fontSize: 12.sp)),
                  ],
                ),
              ),
              subtitle: FlutterCustomText(
                text: n['description']!,
                color: Colors.white,
                fontSize: 12.sp,
              ),
            ),
          ),
        );
      },
    );
  }
}

class PaymentNotificationList extends StatelessWidget {
  final List<Map<String, String>> notifications;
  const PaymentNotificationList({super.key, required this.notifications});

  @override
  Widget build(BuildContext context) {
    if (notifications.isEmpty) {
      return Center(
        child: FlutterCustomText(
          text: "No payment notifications found.",
          color: Colors.white,
          fontSize: 14.sp,
        ),
      );
    }
    return ListView.builder(
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final p = notifications[index];
        final chitValue = p['chit_value']!;
        final message = p['message']!;
        // Always use gold color border
        const goldColor = Color(0xFFDEAB3D);

        return Padding(
          padding: const EdgeInsets.all(10),
          child: Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: goldColor),
              color: Colors.black.withOpacity(0.2),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Use bell gif as leading
                GifView.asset(
                  'assets/bell.gif',
                  height: 40.h,
                  width: 40.h,
                  frameRate: 30,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GradientText(
                        text: "Chit Value: ₹$chitValue",
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        message,
                        style: GoogleFonts.inriaSans(
                          color: Colors.white,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
