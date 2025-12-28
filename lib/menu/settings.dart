import 'dart:convert';

import 'package:backbone/menu/permission.dart';
import 'package:backbone/menu/update.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gif_view/gif_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_services.dart';
import '../utils/gradient_icon.dart';
import '../utils/gradient_text.dart';

class SettingsPage extends StatelessWidget {
  Future<void> deleteUserData(BuildContext context) async {
    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    final prefs = await SharedPreferences.getInstance();
    final cusid = prefs.getString('customer_id') ?? '146';

    try {
      final response = await http.post(
        url,
        body: {
          'type': '1050',
          'cid': '98387658',
          'cus_id': cusid,
          'lt': '1234',
          'ln': '1234',
          'device_id': '1234',
          'token': '12344',
        },
      );

      final data = json.decode(response.body);
      debugPrint("Delete Response: $data");

      if (response.statusCode == 200 &&
          data['error_msg'] == 'Deleted successfully') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("User data deleted successfully."),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? "Failed to delete user data."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint("API Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Something went wrong. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.black,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          title: Text(
            "Confirm Delete",
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            "Are you sure you want to delete your user data?",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                deleteUserData(context);
              },
              child: Text("Delete", style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(Icons.arrow_back_ios)),
        backgroundColor: Color(0xff000000),
        title: Text('Settings',
            style: GoogleFonts.inriaSans(color: Color(0xffFFFFFF))),
        iconTheme: IconThemeData(color: Color(0xffFFFFFF)),
        actions: [
          GestureDetector(
            onTap: () async {
              if (whatsappNumber == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("WhatsApp number not available")),
                );
                return;
              }

              final cleanNumber = whatsappNumber!.replaceAll("+", "");
              final message = Uri.encodeComponent("Hello, I need assistance.");
              final url = "https://wa.me/$cleanNumber?text=$message";

              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(Uri.parse(url),
                    mode: LaunchMode.externalApplication);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Could not open WhatsApp")),
                );
              }
            },
            child: GifView.asset(
              'assets/whatsapp.gif',
              height: 46.h,
              width: 46.h,
              frameRate: 30,
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          ListTile(
            leading: GradientIcon(
                child: Icon(
                  Icons.system_update,
                  color: Colors.white,
                )),
            title: GradientText(
              text: "Update",
              fontSize: 14,
            ),
            trailing: GradientIcon(
                child: Icon(Icons.arrow_forward_ios_rounded)),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => UpdateScreen()));
            },
          ),
          Divider(
            color: Colors.yellow,
            indent: 10,
            endIndent: 10,
          ),
          ListTile(
            leading: GradientIcon(
                child: Icon(
                  Icons.settings_suggest_rounded,
                  color: Colors.white,
                )),
            title: GradientText(
              text: "Permission",
              fontSize: 14,
            ),
            trailing: GradientIcon(
                child: Icon(Icons.arrow_forward_ios_rounded)),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => PermissionsScreen()));
            },
          ),
          Divider(
            color: Colors.yellow,
            indent: 10,
            endIndent: 10,
          ),
          ListTile(
            leading: GradientIcon(
                child: Icon(
                  Icons.credit_card_off_outlined,
                  color: Colors.white,
                )),
            title: GradientText(
              text: "Delete User Data",
              fontSize: 14,
            ),
            trailing: GradientIcon(
                child: Icon(Icons.arrow_forward_ios_rounded)),
            onTap: () {
              showDeleteConfirmationDialog(context); // 👈 confirmation popup
            },
          ),
          Divider(
            color: Colors.yellow,
            indent: 10,
            endIndent: 10,
          ),
        ],
      ),
    );
  }
}
