import 'dart:convert';
import 'dart:io';
import 'package:backbone/MyChit/PaymentPage.dart';
import 'package:backbone/constant/app_colors.dart';
import 'package:backbone/utils/svg_image.dart';
import 'package:flutter/material.dart';
import 'package:backbone/constant/app_images.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../login/bottom_navigation/payment.dart';
import '../services/api_services.dart';
import '../services/api_services.dart' as globals;
import '../utils/flutter_custom_text.dart';
import '../utils/gradient_coloured_button.dart';
import '../utils/gradient_text.dart';
import 'package:gif_view/gif_view.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
 import 'package:razorpay_flutter/razorpay_flutter.dart';
class Mychit extends StatefulWidget {
  const Mychit({super.key});

  @override
  State<Mychit> createState() => _MychitState();
}

class _MychitState extends State<Mychit> {
   late Razorpay _razorpay;
  bool _isDownloading = false;
  bool _isLoading = true;
  String name = 'Unknown';
  String id = '0';
  String errorMessage = '0';
  File? _profileImage;
  void getCustomer() async {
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
      if (result.containsKey('User Details') && result['User Details'] != null) {
        final userDetails = result['User Details'];
        print(userDetails);
        setState(() {
           name = userDetails['name']?.toString() ?? 'Unknown';
           id = userDetails['User_id']?.toString() ?? 'null';
          // name = userDetails['name'] ?? 'Unknown';
          // id = userDetails['cus_id'].toString();
          print("ggghgjhg+$id");
        });
      }
      if (result['error'] == true && result['error_msg'] != null) {
      }

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Server error: ${response.statusCode}")),
      );
      setState(() {
        name = 'Unknown';
        id = '108';
      });
    }
  }

  List<Color> gradients = [
    Color(0xFFBF9347),
    Color(0xFFFBF398),
    Color(0xFFF0D571),
    Color(0xFFF9F194),
    Color(0xFFDEAB3D),
  ];
  bool showdata = false;

  List<String> chitNames = [
    "Chit A",
    "Chit B",
    "Chit C",
    "Chit D",
    "Chit E",
    "Chit F",
    "Chit G",
  ];
  List<Map<String, dynamic>> chitDetails = [];

  List<bool> _checkboxStates = [];
  List<bool> _isEditingList = [];
  List<TextEditingController> _controllers = [];
  List<bool> _isDownloadingList = [];
  bool _isExpanded = false;




   String totalChitValue = '0';
   String pricedChitValue = '0';
   String unpricedChitValue = '0';
   String pricedChitCount = '0';
   String unpricedChitCount = '0';


  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    getCustomer();
    fetchMonthlyChitDetails();
    fetchChitOverview();
    _loadProfileImage();
    _checkboxStates = List<bool>.filled(chitNames.length, false);
    _isEditingList = List<bool>.filled(chitNames.length, false);
    _controllers = List.generate(
      chitNames.length,
          (index) => TextEditingController(),
    );
    _isDownloadingList = List<bool>.filled(chitNames.length, false);
  }
  void _loadProfileImage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? path = prefs.getString('profile_image_path');

    if (path != null && mounted) {
      setState(() {
        _profileImage = File(path);
      });
    }
  }
  void _toggleCheckbox(int index) {
    setState(() {
      _checkboxStates[index] = !_checkboxStates[index];
    });
  }

  int get selectedCount {
    return _checkboxStates.where((isSelected) => isSelected).length;
  }



  void _toggleDownload(int index) {
    setState(() {
      _isDownloadingList[index] = !_isDownloadingList[index];
    });
  }
  @override
  void dispose() {
     _razorpay.clear(); // Removes all listeners
    super.dispose();
  }
  Future<void> fetchMonthlyChitDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    final cusId = prefs.getString('customer_id') ?? '';

    try {
      final response = await http.post(
        url,
        body: {
          'type': '1116',
          'cus_id': cusId,  //cusId
          'cid': '98387658',
          'lt': '12345',
          'ln': '12345',
          'device_id': '12345',
          'token': '145',
          'tok': '145',
          'col_type': '1',
        },
      );

      print('Monthly Chit Details Response Status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Monthly Chit Details Response: $data');
        setState(() {
          if (data['monthly_list'] != null && data['monthly_list'] is List) {
            chitDetails = List<Map<String, dynamic>>.from(
              data['monthly_list'].map((item) => {
                'chit_Name': item['Chit Name']?.toString() ?? 'N/A',
                'chit_Value': item['Chit Value']?.toString() ?? 'N/A',
                'no_Ins': item['No Ins']?.toString() ?? 'N/A',
                'paid_Due': item['Paid Due']?.toString() ?? 'N/A',
                'action_Date': item['Action Date']?.toString() ?? 'N/A',
                'status': item['Status']?.toString() ?? 'N/A',
                'current_Balance': item['Current Balance ']?.toString() ?? 'N/A',
                'ins_Amount': item['Ins Amount ']?.toString() ?? 'N/A',
                'chitId': item['Chit_id']?.toString() ?? 'N/A',
                'token': item['t_no']?.toString() ?? '0',
                'due': item['Due']?.toString() ?? '0',
                'runningBal': item['cur_run_bal']['running_amt']?.toString() ?? 'N/A',
                'duedate': item['Ag_date']?.toString() ?? 'N/A',

              }),
            );
            showdata = chitDetails.isNotEmpty;


            print('Parsed chitDetails: $chitDetails');
            print('showdata: $showdata');
          } else {
            print('monthly_list key missing or invalid.');
            showdata = false;
            chitDetails = [];
          }
          _isLoading = false;
        });
      } else {
        print('Monthly Chit Details Error: ${response.body}');
        setState(() {
          showdata = false;
          chitDetails = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Monthly Chit Details Network Error: $e');
      setState(() {
        showdata = false;
        chitDetails = [];
        _isLoading = false;
      });
    }
  }

  Future<bool> requestStoragePermission() async {
    if (await Permission.manageExternalStorage.isGranted || await Permission.storage.isGranted) {
      return true;
    }

    final status = await Permission.manageExternalStorage.request();
    return status.isGranted;
  }
  Future<void> downloadQR(BuildContext context) async {
    if (!Platform.isAndroid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Download is only supported on Android')),
      );
      return;
    }

    // Request permission
    final status = await Permission.storage.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Storage permission denied.')),
      );
      return;
    }

    try {
      final imagePath = 'assets/Qr.jpeg'; // ✅ Get the correct asset path
      final byteData = await rootBundle.load(imagePath); // ✅ Load image
      final bytes = byteData.buffer.asUint8List();

      // Set up the path to Downloads folder
      final downloadDir = Directory('/storage/emulated/0/Download');
      if (!downloadDir.existsSync()) {
        downloadDir.createSync(recursive: true);
      }

      final filePath = '${downloadDir.path}/downloaded_image_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image downloaded successfully to: $filePath')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }


  void showQRDialog(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white, // Dark background
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Scan to Pay",
                style: GoogleFonts.inriaSans(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black, // White text
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                // onTap: () async {
                //   Navigator.pop(context);
                //
                //   bool granted = await requestStoragePermission();
                //   if (granted) {
                //     print("hiiiiii"); // should now print
                //     await downloadQR(context);
                //   } else {
                //     openAppSettings();
                //     print("Permission not granted");
                //   }
                // },


                onTap: () {
                  downloadQR(context);
                  // Navigator.pop(context);
                  // double payamount = chitDetails.isNotEmpty
                  //     ? double.tryParse(chitDetails[index]['ins_Amount'] ?? '0') ?? 0.0
                  //     : 0.0;
                  // requestStoragePermission();
                },
                child: Image.asset(
                  'assets/Qr.jpeg',
                  width: 200,
                  height: 200,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Scan or tap the QR code with any UPI app to complete the payment.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inriaSans(
                  fontSize: 14.sp,
                  color: Colors.black, // White text
                ),
              ),
              const SizedBox(height: 16),

              /// 👉 Gradient Button
              Container(
                width: double.infinity,
                height: 45.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: AppColors().gradients,
                  ),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // openRazorpayCheckout();
                    double payamount = chitDetails.isNotEmpty
                        ? double.tryParse(chitDetails[index]['ins_Amount'] ?? '0') ?? 0.0
                        : 0.0;
                    //
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Proceedtopay(
                          userName: name,     // replace with actual name variable
                          userId: id,         // replace with actual id variable
                          amount: payamount,
                        ),
                      ),
                    );
                  },

                  // onPressed: () {
                  //   Navigator.pop(context);
                  //   double payamount = chitDetails.isNotEmpty
                  //       ? double.tryParse(chitDetails[index]['ins_Amount'] ?? '0') ?? 0.0
                  //       : 0.0;
                  //   // openRazorpayCheckout();
                  // },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Continue",
                    style: GoogleFonts.inriaSans(
                      fontSize: 14.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }



   Future<void> fetchChitOverview() async {
     if (id.isEmpty) {
       setState(() {
         errorMessage = "User ID not available for chit overview";

       });
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text(errorMessage)),
       );
       return;
     }
     final prefs = await SharedPreferences.getInstance();

     try {
       final chitResponse = await http.post(

         Uri.parse('https://chitsoft.in/wapp/api/m_api/'),
         body: {
           'type': '1106',
           'cid': '98387658',
           'ln': '34424',
           'lt': '3523242',
           'device_id': '24424',
           'led_id': prefs.get('customer_id')
         },
       ).timeout(Duration(seconds: 10)); // Added timeout for robustness

       print('Chit API Response Status: ${chitResponse.statusCode}'); // Debug log
       print('Chit API Response Body: ${chitResponse.body}'); // Debug log

       if (chitResponse.statusCode == 200) {
         final chitData = jsonDecode(chitResponse.body);
         final overview = chitData['over view'] as List<dynamic>?;

         if (overview != null && overview.isNotEmpty) {
           int totalValue = 0;
           int pricedValue = 0;
           int unpricedValue = 0;
           int pricedCount = 0;
           int unpricedCount = 0;

           for (var item in overview) {
             int chValue = int.tryParse(item['ch_value'] ?? '0') ?? 0;
             totalValue += chValue;
             if (item['paid'] == 'Y') {
               pricedValue += chValue;
               pricedCount++;
             } else {
               unpricedValue += chValue;
               unpricedCount++;
             }
           }

           setState(() {
             totalChitValue = totalValue.toString();
             pricedChitValue = pricedValue.toString();
             unpricedChitValue = unpricedValue.toString();
             pricedChitCount = pricedCount.toString();
             unpricedChitCount = unpricedCount.toString();

             errorMessage = '';
           });
         } else {
           setState(() {
             errorMessage = "No chit overview data found in API response";

           });
           
         }
       } else {
         setState(() {
           errorMessage = "Failed to load chit overview: ${chitResponse.statusCode}";

         });
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text(errorMessage)),
         );
       }
     } catch (e) {
       setState(() {
         errorMessage = "Error loading chit overview: $e";

       });
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text(errorMessage)),
       );
     }
   }
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    debugPrint("SUCCESS: ${response.paymentId}");
    // Navigate or update state here
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint("ERROR: ${response.code} - ${response.message}");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint("WALLET: ${response.walletName}");
  }
  Future<void> _launchUPI(BuildContext context, {String? amount}) async {
    final upiUrlString =
        'upi://pay?pa=wlpos.2874476a@kvb'
        '&pn=FOXL CHITS FUND PRIVATE LIMITED'
        '&cu=INR'
        '${amount != null ? '&am=$amount' : ''}'
        '&tn=Chit Payment';

    final Uri upiUrl = Uri.parse(upiUrlString);

    if (Platform.isAndroid || Platform.isIOS) {
      if (await canLaunchUrl(upiUrl)) {
        await launchUrl(upiUrl, mode: LaunchMode.externalApplication);
      } else {
        _showNoUPIDialog(context);
      }
    }
  }
  void _showNoUPIDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No UPI App Found'),
        content: const Text(
          'No UPI app found on your device or UPI is not supported. Please install Google Pay or any UPI app to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final url = Platform.isIOS
                  ? 'https://apps.apple.com/in/app/google-pay-save-and-pay/id1193357041'
                  : 'https://play.google.com/store/apps/details?id=com.google.android.apps.nbu.paisa.user';
              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
              }
              Navigator.pop(context);
            },
            child: const Text('Get Google Pay'),
          ),
        ],
      ),
    );
  }


  void openRazorpayCheckout() {
    var options = {
      'key': 'rzp_test_1DP5mm0lF5G5ag',
      'amount': 50000, // in paise (₹500.00)
      'name': 'Your Business Name',
      'description': 'Payment for Chit',
      'prefill': {
        'contact': '9123456789',
        'email': 'test@example.com',
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
 _razorpay.open(options);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 22.w),
                child: Row(
                  children: [
                    FlutterCustomText(
                      text: "($selectedCount Chit selected)",
                      fontSize: 16.sp,
                      color: Colors.white,
                    ),
                    SizedBox(width: 14.w),
                    GifView.asset(
                      'assets/mychit.gif',
                      height: 38.h,
                      width: 38.w,
                      frameRate: 30,
                    ),
                  ],
                ),
              ),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              //   children: [
              //     Text(
              //       "Total Chit Amount:",
              //       style: GoogleFonts.inriaSans(
              //         color: Colors.white,
              //         fontSize: 16.sp,
              //       ),
              //       overflow: TextOverflow.ellipsis,
              //     ),
              //     Padding(
              //       padding: EdgeInsets.only(right: 17.w),
              //       child: GradientText(
              //         text: '₹$totalAmount',
              //         fontSize: 16.sp,
              //       ),
              //     ),
              //     SizedBox(
              //       height: 34.h,
              //       width: 100.w,
              //       child: GradientColoredButton(
              //         borderRadius: BorderRadius.circular(30),
              //         onTap: () {
              //           ScaffoldMessenger.of(context).showSnackBar(
              //             SnackBar(
              //               content: Text("This feature is not available yet."),
              //               backgroundColor: Colors.orange,
              //               duration: Duration(seconds: 2),
              //             ),
              //           );
              //         },
              //         child: FlutterCustomText(
              //           text: 'Pay',
              //           color: AppColors().blackColor,
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
              Padding(
                padding: EdgeInsets.all(8.r),
                child: Column(
                  children: [
                    Container(
                      height: 50.h,
                      width: 334.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GradientText(
                              text: "Current Chit Overview",
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isExpanded = !_isExpanded;
                                });
                              },
                              icon: Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white),
                      ),
                    ),
                    _isExpanded
                        ? Column(
                      children: [
                        SizedBox(height: 20.h),
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              // You can add image picker logic here
                            },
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
                                height: 145,
                                width: 145,
                                decoration: BoxDecoration(
                                  color: Colors.grey,
                                  shape: BoxShape.circle,
                                ),
                                child: _profileImage == null
                                    ? Icon(Icons.person, size: 40.sp)
                                    : ClipOval(
                                  child: Image.file(
                                    _profileImage!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 20.h),
                        Padding(
                          padding: const EdgeInsets.only(left: 36, bottom: 22),
                          child: Row(
                            children: [
                              Text(
                                'Name: ',
                                style: GoogleFonts.inriaSans(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                              GradientText(
                                text: name ?? 'Unknown',
                                fontSize: 20,
                                fontWeight: FontWeight.w400,
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 36),
                          child: Row(
                            children: [
                              Text(
                                'User ID: ',
                                style: GoogleFonts.inriaSans(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                              GradientText(
                                text: id ?? 'Unknown',
                                fontSize: 20,
                                fontWeight: FontWeight.w400,
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.r),
                          child: Column(
                            children: [
                              Container(
                                height: 41.h,
                                width: 320.w,
                                child: Padding(
                                  padding: EdgeInsets.all(8.r),
                                  child: Text(
                                    'Chit Overview',
                                    style: GoogleFonts.inriaSans(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: gradients,
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(20.r),
                                    topRight: Radius.circular(20.r),
                                  ),
                                ),
                              ),
                              Container(
                                width: 320.w,
                                height: 160.h,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    left: 8.0,
                                    right: 8,
                                    top: 8,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(left: 8.0, right: 27),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Total Chit Value",
                                                  style: GoogleFonts.inriaSans(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                GradientText(
                                                  text: totalChitValue == '0' ? 'No data found' : totalChitValue,
                                                  fontSize: 16.sp,
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "UnPriced Chit Value",
                                                  style: GoogleFonts.inriaSans(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                Row(
                                                  children: [
                                                    GradientText(
                                                      text: unpricedChitValue,
                                                      fontSize: 16.sp,
                                                    ),
                                                    SizedBox(width: 5,),
                                                    Container(
                                                      height: 15, // Set desired height
                                                      width: 30, // Or specific width if needed
                                                      padding: EdgeInsets.symmetric(horizontal: 12),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius: BorderRadius.circular(8), // Optional rounded corners
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.grey.withOpacity(0.2),
                                                            spreadRadius: 2,
                                                            blurRadius: 5,
                                                            offset: Offset(0, 2), // Optional shadow
                                                          ),
                                                        ],
                                                      ),
                                                      alignment: Alignment.centerLeft,
                                                      child: Text(
                                                        unpricedChitCount,
                                                        style: TextStyle(
                                                          fontSize: 10, // Set font size to 10
                                                          color: Colors.black, // Text color
                                                        ),
                                                      ),
                                                    ),


                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Priced Chit Value",
                                                  style: GoogleFonts.inriaSans(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                Row(
                                                  children: [
                                                    GradientText(
                                                      text: pricedChitValue,
                                                      fontSize: 16.sp,
                                                    ),
                                                    SizedBox(width: 5,),
                                                    Container(
                                                      height: 15, // Set desired height
                                                      width: 30, // Or specific width if needed
                                                      padding: EdgeInsets.symmetric(horizontal: 12),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius: BorderRadius.circular(8), // Optional rounded corners
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.grey.withOpacity(0.2),
                                                            spreadRadius: 2,
                                                            blurRadius: 5,
                                                            offset: Offset(0, 2), // Optional shadow
                                                          ),
                                                        ],
                                                      ),
                                                      alignment: Alignment.centerLeft,
                                                      child: Text(
                                                        pricedChitCount,
                                                        style: TextStyle(
                                                          fontSize: 10, // Set font size to 10
                                                          color: Colors.black, // Text color
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Padding(
                                      //   padding: const EdgeInsets.all(8.0),
                                      //   child: GradientText(
                                      //     text: "LOANS:",
                                      //     fontSize: 18,
                                      //   ),
                                      // ),
                                      // Padding(
                                      //   padding: const EdgeInsets.all(8.0),
                                      //   child: Row(
                                      //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      //     children: [
                                      //       Column(
                                      //         crossAxisAlignment: CrossAxisAlignment.start,
                                      //         children: [
                                      //           Text(
                                      //             "Interest",
                                      //             style: GoogleFonts.inriaSans(
                                      //               color: Colors.white,
                                      //             ),
                                      //           ),
                                      //           GradientText(
                                      //             text: interest,
                                      //             fontSize: 16.sp,
                                      //           ),
                                      //         ],
                                      //       ),
                                      //       Column(
                                      //         crossAxisAlignment: CrossAxisAlignment.start,
                                      //         children: [
                                      //           Text(
                                      //             "Outstanding Principal",
                                      //             style: GoogleFonts.inriaSans(
                                      //               color: Colors.white,
                                      //             ),
                                      //           ),
                                      //           GradientText(
                                      //             text: outstandingPrincipal,
                                      //             fontSize: 16.sp,
                                      //           ),
                                      //         ],
                                      //       ),
                                      //     ],
                                      //   ),
                                      // ),
                                      // Padding(
                                      //   padding: const EdgeInsets.all(8.0),
                                      //   child: Row(
                                      //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      //     children: [
                                      //       Column(
                                      //         crossAxisAlignment: CrossAxisAlignment.start,
                                      //         children: [
                                      //           Text(
                                      //             "Total Chit Due",
                                      //             style: GoogleFonts.inriaSans(
                                      //               color: Colors.white,
                                      //             ),
                                      //           ),
                                      //           GradientText(
                                      //             text: totalDue,
                                      //             fontSize: 16.sp,
                                      //           ),
                                      //         ],
                                      //       ),
                                      //       Padding(
                                      //         padding: const EdgeInsets.only(left: 12.0),
                                      //         child: SizedBox(
                                      //           height: 30.h,
                                      //           width: 94.w,
                                      //           child: GestureDetector(
                                      //             onTap: () {
                                      //               ScaffoldMessenger.of(context).showSnackBar(
                                      //                 SnackBar(content: Text('Payment option not available')),
                                      //               );
                                      //             },
                                      //             child: Container(
                                      //               decoration: BoxDecoration(
                                      //                 gradient: LinearGradient(
                                      //                   colors: AppColors().gradients,
                                      //                 ),
                                      //                 borderRadius: BorderRadius.circular(20.r),
                                      //               ),
                                      //               child: Center(
                                      //                 child: Text(
                                      //                   "Pay",
                                      //                   style: GoogleFonts.inriaSans(
                                      //                     fontSize: 14.sp,
                                      //                     color: Colors.black,
                                      //                   ),
                                      //                 ),
                                      //               ),
                                      //             ),
                                      //           ),
                                      //         ),
                                      //       ),
                                      //     ],
                                      //   ),
                                      // ),
                                    ],
                                  ),
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.only(
                                    bottomRight: Radius.circular(20.r),
                                    bottomLeft: Radius.circular(20.r),
                                  ),
                                  border: Border.all(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                        : Container(),
                  ],
                ),
              ),
              SizedBox(height: 30.h),
              showdata
                  ? ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: chitDetails.length,
                itemBuilder: (context, index) {
                  print('Building ListView for chitDetails[$index]: ${chitDetails[index]}');
                  return Padding(
                    padding: EdgeInsets.all(8.r),
                    child: Column(
                      children: [
                        Container(
                          height: 48.h,
                          width: 320.w,
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: gradients,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20.r),
                              topRight: Radius.circular(20.r),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => _toggleCheckbox(index),
                                    child: Icon(
                                      _checkboxStates[index]
                                          ? Icons.check_box
                                          : Icons.check_box_outline_blank,
                                      size: 24.sp,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  _isEditingList[index]
                                      ? SizedBox(
                                    width: 150.w,
                                    child: TextFormField(
                                      controller: _controllers[index],
                                      style: GoogleFonts.inriaSans(
                                        fontSize: 16.sp,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      autofocus: true,
                                      decoration: InputDecoration(
                                        contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                                        isDense: true,
                                        border: InputBorder.none,
                                      ),
                                      onFieldSubmitted: (value) {
                                        setState(() {
                                          chitNames[index] = value;
                                          _isEditingList[index] = false;
                                        });
                                      },
                                    ),
                                  )
                                      : SizedBox(
                                    width: 150.w,
                                    child: Text(
                                      chitDetails[index]['chit_Name']?.toString() ?? 'N/A',
                                      style: GoogleFonts.inriaSans(
                                        fontSize: 16.sp,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    "Chit Id :",
                                    style: GoogleFonts.inriaSans(

                                      fontSize: 14.sp,
                                    ),
                                  ),
                                  Text(
                                    chitDetails[index]['chitId']?.toString() ?? 'N/A',
                                    style: GoogleFonts.inriaSans(

                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 320.w,
                          height: 200.h,
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.2),
                            border: Border.all(color: Colors.white),
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(20.r),
                              bottomRight: Radius.circular(20.r),
                            ),
                          ),
                          child: Column(children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Chit Value",
                                          style: GoogleFonts.inriaSans(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                        GradientText(
                                          text: chitDetails[index]['chit_Value']?.toString() ?? 'N/A',
                                          fontSize: 14.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Spacer(),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Group Id/T No",
                                          style: GoogleFonts.inriaSans(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            GradientText(
                                              text: chitDetails[index]['chit_Name']?.toString() ?? 'N/A',
                                              fontSize: 14.sp,
                                            ),
                                            SizedBox(width: 5.w,),
                                            Container(
                                              height: 15, // Set desired height
                                              width: 30, // Or specific width if needed
                                              padding: EdgeInsets.symmetric(horizontal: 12),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(8), // Optional rounded corners
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.grey.withOpacity(0.2),
                                                    spreadRadius: 2,
                                                    blurRadius: 5,
                                                    offset: Offset(0, 2), // Optional shadow
                                                  ),
                                                ],
                                              ),
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                chitDetails[index]['token']?.toString() ?? 'N/A',
                                                style: TextStyle(
                                                  fontSize: 10, // Set font size to 10
                                                  color: Colors.black, // Text color
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 5,),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Auction Status",
                                          style: GoogleFonts.inriaSans(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                        GradientText(
                                          text: chitDetails[index]['status']?.toString() ?? 'N/A',
                                          fontSize: 14.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Spacer(),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Total Inst/Due",
                                          style: GoogleFonts.inriaSans(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            GradientText(
                                              text: chitDetails[index]['no_Ins']?.toString() ?? 'N/A',
                                              fontSize: 14.sp,
                                            ),
                                            SizedBox(width: 5.w,),
                                            Container(
                                              height: 15, // Set desired height
                                              width: 30, // Or specific width if needed
                                              padding: EdgeInsets.symmetric(horizontal: 12),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(8), // Optional rounded corners
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.grey.withOpacity(0.2),
                                                    spreadRadius: 2,
                                                    blurRadius: 5,
                                                    offset: Offset(0, 2), // Optional shadow
                                                  ),
                                                ],
                                              ),
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                chitDetails[index]['due']?.toString() ?? '0',
                                                style: TextStyle(
                                                  fontSize: 10, // Set font size to 10
                                                  color: Colors.black, // Text color
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                ],
                              ),
                            SizedBox(height: 5,),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Due Date",
                                          style: GoogleFonts.inriaSans(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                        GradientText(
                                          text: chitDetails[index]['duedate']?.toString() ?? 'N/A',
                                          fontSize: 14.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Spacer(),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Running Bal",
                                          style: GoogleFonts.inriaSans(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                        GradientText(
                                          text: chitDetails[index]['runningBal']?.toString() ?? 'N/A',
                                          fontSize: 14.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            SizedBox(height: 5,),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Due Amount",
                                          style: GoogleFonts.inriaSans(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                        GradientText(
                                          text: chitDetails[index]['ins_Amount']?.toString() ?? 'N/A',
                                          fontSize: 14.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Spacer(),
                                  GestureDetector(
                                    onTap: () {
                                      showQRDialog(context,index); //  call the QR popup dialog
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 28.w),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: AppColors().gradients,
                                        ),
                                        borderRadius: BorderRadius.circular(20.r),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "Pay",
                                          style: GoogleFonts.inriaSans(
                                            fontSize: 14.sp,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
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
              )
                  : Center(
                child: Text(
                  'No chit details found',
                  style: GoogleFonts.inriaSans(color: Colors.white, fontSize: 16.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}