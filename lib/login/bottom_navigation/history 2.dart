import 'dart:convert';
import 'package:backbone/constant/app_colors.dart';
import 'package:backbone/utils/gradient_container.dart';
import 'package:backbone/utils/gradient_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gif_view/gif_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChitHistoryScreen extends StatefulWidget {
  @override
  _ChitHistoryScreenState createState() => _ChitHistoryScreenState();
}

class _ChitHistoryScreenState extends State<ChitHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors().blackColor,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.w),
                child: GradientContainer(
                  vertPadding: 0,
                  horPadding: 0,
                  borderRadius: BorderRadius.circular(50.r),
                  child: TabBar(
                    controller: _tabController,
                    labelStyle: TextStyle(
                      fontFamily: 'InriaSans',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontFamily: 'InriaSans',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                    indicator: BoxDecoration(
                      gradient: LinearGradient(colors: AppColors().gradients),
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    indicatorColor: Colors.transparent,
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    tabs: const [
                      Tab(text: 'Chit History'),
                      Tab(text: 'Payment History'),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 15.h),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [ChitHistoryTab(), PaymentHistoryTab()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChitHistoryTab extends StatefulWidget {
  const ChitHistoryTab({super.key});

  @override
  State<ChitHistoryTab> createState() => _ChitHistoryTabState();
}

class _ChitHistoryTabState extends State<ChitHistoryTab> {
  List<Color> gradients = [
    const Color(0xFFBF9347),
    const Color(0xFFFBF398),
    const Color(0xFFF0D571),
    const Color(0xFFF9F194),
    const Color(0xFFDEAB3D),
  ];

  List<ChitDetail> chitDetails = [];

  @override
  void initState() {
    super.initState();
    fetchChitDetails();
  }

  Future<void> fetchChitDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final cusId = prefs.getString('customer_id') ?? '';

    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');

    try {
      final response = await http.post(
        url,
        body: {
          'type': '1116',
          'cus_id': '34',
          'cid': '98387658',
          'lt': '12345',
          'ln': '12345',
          'device_id': '12345',
          'token': '145',
          'tok': '145',
          'col_type': '1',
        },
      );

      if (response.statusCode == 200) {
        print('ggg$cusId');
        final data = jsonDecode(response.body);

        if (data['monthly_list'] != null && data['monthly_list'] is List) {
          final details = List<Map<String, dynamic>>.from(data['monthly_list']);
          setState(() {
            chitDetails = details.map((e) => ChitDetail.fromJson(e)).toList();
          });
        } else {
          print('No monthly_list data found.');
        }
      } else {
        print('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Network error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    bool hasValidData = chitDetails.isNotEmpty;

    if (!hasValidData) {
      return const Center(
        child: Text(
          'No data found',
          style: TextStyle(color: Colors.white, fontFamily: 'InriaSans'),
        ),
      );
    }

    return ListView.builder(
      itemCount: chitDetails.length,
      itemBuilder: (context, index) {
        final chit = chitDetails[index];
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Container(
                height: 41.w,
                width: 320.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradients,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text(
                        chit.chitName,
                        style: GoogleFonts.inriaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 190.h,
                width: 320.w,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                  ),
                  border: Border.all(color: Colors.white),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _labelValue('Chit Value',
                              chit.chitValue == 'null' ? 'No Data' : '₹ ${chit.chitValue}'),
                          _labelValue('Total Inst', chit.noIns),
                          _labelValue('Auction Date', chit.actionDate),
                        ],
                      ),
                    ),
                    SizedBox(width: 60.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _labelValue('Running Bal',
                            chit.paidDue == 'null' ? '₹ 0' : chit.paidDue),
                        Text(
                          'Status',
                          style: GoogleFonts.inriaSans(color: Colors.white),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          chit.status.trim(),
                          style: GoogleFonts.inriaSans(
                            color: chit.status.trim().toLowerCase() == 'completed'
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _labelValue(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.inriaSans(color: Colors.white)),
          GradientText(text: value),
        ],
      ),
    );
  }
}

class ChitDetail {
  final String chitName;
  final String chitValue;
  final String noIns;
  final String paidDue;
  final String actionDate;
  final String status;

  ChitDetail({
    required this.chitName,
    required this.chitValue,
    required this.noIns,
    required this.paidDue,
    required this.actionDate,
    required this.status,
  });

  factory ChitDetail.fromJson(Map<String, dynamic> json) {
    return ChitDetail(
      chitName: json['Chit Name']?.toString() ?? 'null',
      chitValue: json['Chit Value']?.toString() ?? 'null',
      noIns: json['No Ins']?.toString() ?? 'null',
      paidDue: json['cur_run_bal']['running_amt']?.toString() ?? 'null',
      actionDate: json['Ag_date']?.toString() ?? 'N/A',
      status: json['Status']?.toString() ?? 'null',
    );
  }
}

class PaymentHistoryTab extends StatefulWidget {
  const PaymentHistoryTab({super.key});

  @override
  State<PaymentHistoryTab> createState() => _PaymentHistoryTabState();
}

class _PaymentHistoryTabState extends State<PaymentHistoryTab> {
  List<dynamic> receipts = [];
  List<dynamic> subscribers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchReceipts();
  }

  Future<void> fetchReceipts() async {
    final prefs = await SharedPreferences.getInstance();
    final cusId = prefs.getString('customer_id') ?? '';
    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');

    final response = await http.post(
      url,
      body: {
        'type': '1113',
        'led_id': cusId,
        'cid': '98387658',
        'lt': '1234',
        'ln': '1234',
        'device_id': '1234',
        'token': '12344',
        'tok': '1234',
      },
    );

    if (response.statusCode == 200) {
      print('hhh $cusId');
      final data = json.decode(response.body);
      print(data);
      setState(() {
        receipts = data['receipts'] ?? [];
        subscribers = data['subscriber_details'] ?? [];
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget paymentTile(String gname, String amount, String date) {
    return Column(
      children: [
        ListTile(
          leading: GifView.asset(
            'assets/history.gif',
            height: 51.h,
            width: 47.h,
            frameRate: 30,
          ),
          title: GradientText(
            text: gname,
            fontWeight: FontWeight.bold,
            fontSize: 13.sp,
          ),
          subtitle: Text(
            "Amount: ₹$amount\nDate: $date",
            style: GoogleFonts.inriaSans(color: Colors.white),
          ),
          trailing: Container(
            height: 20,
            width: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.green),
            ),
            child: Center(
              child: Text('Paid', style: TextStyle(color: Colors.green)),
            ),
          ),
        ),
        GradientDivider(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (receipts.isEmpty) {
      return Center(
        child: Text("No receipts found", style: TextStyle(color: Colors.white)),
      );
    }

    return ListView.builder(
      itemCount: receipts.length,
      itemBuilder: (context, index) {
        final receipt = receipts[index];
        final gname = (index < subscribers.length) ? subscribers[index]['gname'] ?? '' : '';
        return paymentTile(
          gname,
          receipt['amount'].toString(),
          receipt['date'] ?? '',
        );
      },
    );
  }
}

class GradientDivider extends StatelessWidget {
  final List<Color> gradients = [
    Color(0xFFBF9347),
    Color(0xFFFBF398),
    Color(0xFFF0D571),
    Color(0xFFF9F194),
    Color(0xFFDEAB3D),
  ];

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: gradients,
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(bounds),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Container(
          height: 0.50,
          width: double.infinity,
          color: Colors.white,
        ),
      ),
    );
  }
}