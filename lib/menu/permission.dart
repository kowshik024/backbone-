import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/gradient_icon.dart';
import '../utils/gradient_text.dart';

class PermissionsScreen extends StatefulWidget {
  @override
  _PermissionsScreenState createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  bool locationService = false;
  bool contactsPermission = false;
  bool cameraPermission = false;
  bool phoneMessagesPermission = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    locationService = await Permission.location.isGranted;
    contactsPermission = await Permission.contacts.isGranted;
    cameraPermission = await Permission.camera.isGranted;
    phoneMessagesPermission = await Permission.phone.isGranted;
    setState(() {});
  }

  Future<void> _requestPermission(Permission permission, String type) async {
    final result = await permission.request();
    if (result.isGranted) {
      setState(() {
        switch (type) {
          case "Location":
            locationService = true;
            break;
          case "Contacts":
            contactsPermission = true;
            break;
          case "Camera":
            cameraPermission = true;
            break;
          case "Phone":
            phoneMessagesPermission = true;
            break;
        }
      });
    } else {
      openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        title: Text('Permissions', style: GoogleFonts.inriaSans(color: Colors.white)),
      ),
      body: ListView(
        children: [
          permissionTile("Location Service", locationService, Icons.location_on, () {
            _requestPermission(Permission.location, "Location");
          }),
          permissionTile("Contacts Permissions", contactsPermission, Icons.contacts, () {
            _requestPermission(Permission.contacts, "Contacts");
          }),
          permissionTile("Camera Permissions", cameraPermission, Icons.camera_alt, () {
            _requestPermission(Permission.camera, "Camera");
          }),
          permissionTile("Phone & Messages Permissions", phoneMessagesPermission, Icons.message, () {
            _requestPermission(Permission.phone, "Phone");
          }),
        ],
      ),
    );
  }

  Widget permissionTile(String title, bool value, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          GradientIcon(child: Icon(icon, color: Colors.white)),
          const SizedBox(width: 16),
          Expanded(child: GradientText(text: title, fontSize: 16)),
          Switch(
            value: value,
            onChanged: (_) => onTap(),
            activeColor: const Color(0xffDEAB3D),
          ),
        ],
      ),
    );
  }
}
