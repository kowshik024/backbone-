import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../constant/app_colors.dart';

class Proceedtopay extends StatefulWidget {
  final double amount;
  final String userId;
  final String userName;

  const Proceedtopay({
    super.key,
    required this.amount,
    required this.userId,
    required this.userName,
  });

  @override
  State<Proceedtopay> createState() => _ProceedtopayState();
}

class _ProceedtopayState extends State<Proceedtopay> {
  late TextEditingController _amountController;
  late TextEditingController _chitController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.amount.toStringAsFixed(0),
    );
    _chitController = TextEditingController(text: 'May Chit (1 Lakh)');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _chitController.dispose();
    super.dispose();
  }
  Future<void> _launchUPI(BuildContext context, {required String amount}) async {
    final upiUrlString =
        'upi://pay?pa=wlpos.2874476a@kvb'
        '&pn=BACKBONE CHITS FUND PRIVATE LIMITED'
        '&tn=Chit Payment'
        '&am=$amount'
        '&cu=INR';

    final Uri upiUrl = Uri.parse(upiUrlString);

    if (Platform.isAndroid || Platform.isIOS) {
      if (await canLaunchUrl(upiUrl)) {
        await launchUrl(upiUrl, mode: LaunchMode.externalApplication);
      } else {
        _showNoUPIDialog(context);
      }
    }
  }



  // Future<void> _launchUPI(BuildContext context, {String? amount}) async {
  //   final upiUrl =
  //       'upi://pay?pa=wlpos.2874476a@kvb=BACKBONE CHIT FUNDS PRIVATE LIMITED=INR'
  //       '${amount != null ? '&am=$amount' : ''}'
  //       '&tn=Chit Payment';
  //
  //   if (Platform.isAndroid) {
  //     if (await canLaunchUrl(Uri.parse(upiUrl))) {
  //       await launchUrl(Uri.parse(upiUrl), mode: LaunchMode.externalApplication);
  //     } else {
  //       _showNoUPIDialog(context);
  //     }
  //   } else if (Platform.isIOS) {
  //     // Try to open Google Pay on iOS
  //     const gpayScheme = 'gpay://';
  //     if (await canLaunchUrl(Uri.parse(gpayScheme))) {
  //       await launchUrl(Uri.parse(gpayScheme), mode: LaunchMode.externalApplication);
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Complete the payment in Google Pay manually.'),
  //         ),
  //       );
  //     } else {
  //       _showNoUPIDialog(context);
  //     }
  //   }
  // }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pay',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Stack(
        children: [

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.95,
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.all(0),
                  child: Card(
                    elevation: 12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'User ID',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              widget.userId,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Enter Amount',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),

                          TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.inter(fontSize: 16),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              hintText: 'Enter amount',
                              hintStyle: GoogleFonts.inter(color: Colors.grey),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              filled: true,
                              fillColor: Colors.white, // 👈 White background
                            ),
                          ),

                          //  const SizedBox(height: 18),
                          // Text(
                          //   'Selected Chit Scheme',
                          //   style: GoogleFonts.inter(
                          //     fontWeight: FontWeight.w600,
                          //     fontSize: 15,
                          //     color: Colors.black87,
                          //   ),
                          // ),
                        //  const SizedBox(height: 6),
                          // TextField(
                          //   controller: _chitController,
                          //   readOnly: true,
                          //   style: GoogleFonts.inter(fontSize: 16),
                          //   decoration: InputDecoration(
                          //     contentPadding: const EdgeInsets.symmetric(
                          //       horizontal: 14,
                          //       vertical: 14,
                          //     ),
                          //     hintText: 'Enter chit scheme',
                          //     hintStyle: GoogleFonts.inter(color: Colors.grey),
                          //     border: OutlineInputBorder(
                          //       borderRadius: BorderRadius.circular(10),
                          //       borderSide: BorderSide(
                          //         color: Colors.grey.shade300,
                          //       ),
                          //     ),
                          //     filled: true,
                          //     fillColor: Colors.grey[100],
                          //   ),
                          // ),
                          //const SizedBox(height: 28),
                          //Divider(thickness: 1.2, color: Colors.grey.shade300),
                          //const SizedBox(height: 18),
                          Center(
                            child: Column(
                              children: [
                                const SizedBox(height: 18),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  child: GestureDetector(
                                    onTap: () async {
                                      await _launchUPI(
                                        context,
                                        amount: _amountController.text,
                                      );
                                    },
                                    child: Column(
                                      // Add additional content if needed
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Gradient button
                                SizedBox(
                                  width: 180,
                                  height: 44,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      gradient: LinearGradient(
                                        colors: AppColors().gradients, // Use your custom gradient
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        await _launchUPI(
                                          context,
                                          amount: _amountController.text,
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        padding: EdgeInsets.zero,
                                      ),
                                      child: Text(
                                        'Pay Now',
                                        style: GoogleFonts.inter(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                              ],
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}