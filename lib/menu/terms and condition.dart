import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/flutter_custom_text.dart';
import '../utils/gradient_text.dart';

class Terms extends StatelessWidget {
  const Terms({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: FlutterCustomText(
          text: "Terms & Conditions",
          color: Colors.white,
          fontSize: 20.sp,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionTitle("BACKBONE CHIT FUND TERMS & CONDITIONS"),
            sectionItem(" Subscriber Details", "The agreement will detail the names and addresses of all subscribers, the number of tickets each subscriber holds, and the total number of installments."),
            sectionItem(" Bank Where Chit Money May Be Deposited", "The chit moneys shall be deposited in any of the banks approved under the provisions of the Chit Funds Act, 1982:\n1. DBS\n2. City Union Bank\n3. Karur Vysya Bank\n4. Indian Bank\n5. Axis Bank\n6. Indian Overseas Bank\n7. Punjab National Bank\n8. State Bank of India\nAnd all other banks approved under the Chit Funds Act, 1982."),
            sectionItem(" Bidding Process", "Terms related to the bidding process, such as the maximum and minimum bidding limits, will be outlined. For example, a minimum bidding limit might be 5% and a maximum bidding limit might be 30/40%."),
            sectionItem(" Prize Distribution", "The agreement clarifies how the winning subscriber is determined (through auction or lucky draw) and the timeline for prize money disbursement."),
            sectionItem(" Foreman's Role", "The foreman's responsibilities for managing the fund, collecting installments, conducting auctions, and distributing prize money are clearly defined."),
            sectionItem(" Security", "Subscribers who win the chit amount are typically required to provide security to the company before receiving the prize money."),
            sectionItem(" Agreement Termination", "The terms and conditions will detail the process for terminating membership and handling refunds."),
            sectionItem(" Governing Law", "The agreement specifies the applicable laws that govern the chit fund."),
            sectionItem(" Commencement of Chit", "The agreement will specify the date the chit is expected to commence, and the process for obtaining the necessary approvals from the Registrar."),
            sectionItem(" Limitations of Liability", "The chit fund company may limit its liability for unforeseen circumstances, such as natural disasters or government restrictions, that may affect the fund."),
            sectionItem(" Modifications to Terms", "Chit fund companies typically reserve the right to modify the terms and conditions of the agreement."),
            sectionItem(" Subscriber Obligations", "Subscribers are obligated to make timely payments and adhere to the agreed-upon terms. Defaults can lead to penalties or even termination of membership."),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: GradientText(
        text: title,
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget sectionItem(String title, String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FlutterCustomText(
            text: title,
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
          SizedBox(height: 5.h),
          GradientText(
            text: content,
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
        ],
      ),
    );
  }
}
