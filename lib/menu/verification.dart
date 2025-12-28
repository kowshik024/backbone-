import 'dart:io'; // For File, SocketException
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gif_view/gif_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http; // For HTTP requests
import 'package:shared_preferences/shared_preferences.dart'; // For local storage

// Assuming these are custom widgets/utilities you have
import 'package:backbone/utils/gradient_text.dart'; // Make sure this path is correct
import '../constant/app_colors.dart'; // Make sure this path is correct
import '../utils/flutter_custom_text.dart'; // Make sure this path is correct
import '../utils/gradient_coloured_button.dart'; // Make sure this path is correct

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  _VerificationScreenState createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final ImagePicker _picker = ImagePicker();

  // Using a more descriptive map for uploaded files
  final Map<String, File?> _uploadedFiles = {
    "aadharFront": null,
    "aadharBack": null,
    "panFront": null,
    "panBack": null,
    "salarySlip": null,
    "voterID": null,
    "liveImage": null,
  };

  bool _isUploading = false;
  String? _aadharError;
  String? _panError;
  bool _kycUploaded = false; // State to track if KYC is uploaded

  // Example WhatsApp number (replace or get dynamically)
  final String _whatsappNumber = "+919876543210";

  @override
  void initState() {
    super.initState();
    _getKycUploadStatus();
  }

  /// Fetches the KYC upload status from SharedPreferences.
  Future<void> _getKycUploadStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? kycUploaded = prefs.getBool('kycUploaded');
    // String? kycUploadDate = prefs.getString('kycUploadDate'); // Not directly used for UI, but kept if needed for logging

    if (kycUploaded == true) {
      if (mounted) {
        setState(() {
          _kycUploaded = true;
        });
      }
    }
    // No else block needed as _kycUploaded defaults to false
  }

  /// Picks an image from camera or gallery and updates the state.
  Future<void> _pickImage(String key, {bool fromCamera = false}) async {
    final XFile? image = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80, // Added image quality for potentially smaller files
    );
    if (image != null) {
      if (mounted) {
        setState(() {
          _uploadedFiles[key] = File(image.path);
          // Clear specific errors if the corresponding image is picked
          if (key == "aadharFront" || key == "aadharBack") {
            _aadharError = null;
          } else if (key == "panFront" || key == "panBack") {
            _panError = null;
          }
        });
      }
    }
  }
  // Widget for upload tile (NO CHANGES)
  Widget _uploadTile(String key, {bool useCamera = false}) {
    return Stack(
      alignment: Alignment.topRight,
      children: [
        GestureDetector(
          onTap: () => _pickImage(key, fromCamera: useCamera),
          child: Container(
            width: 70,
            height: 70,
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white),
            ),
            child: _uploadedFiles[key] != null
                ? ClipOval(
              child: Image.file(_uploadedFiles[key]!, fit: BoxFit.cover),
            )
                : const Icon(Icons.add, color: Colors.white),
          ),
        ),
        if (_uploadedFiles[key] != null)
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(4),
              child: const Icon(Icons.check, size: 14, color: Colors.white),
            ),
          ),
      ],
    );
  }
  /// Retrieves user-specific fields from SharedPreferences.
  Future<Map<String, String>> _getUserFields() async {
    final prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('customer_id') ?? '';
    String userName = prefs.getString('customer_name') ?? 'default_customer_name';
    // Assuming 'csi' is also chit_id, adjust if your actual key is different
    final String chitId = prefs.getString('customer_id') ?? '';

    return {
      'type': '1052',
      'cid': '98387658', // Consider if this should be dynamic for a real app
      'lt': '123', // Latitude - consider getting actual location
      'ln': '123', // Longitude - consider getting actual location
      'device_id': '1234', // Device ID - consider getting actual device ID
      'token': '123', // Authentication token - should be dynamic
      'lttok': '123', // Another token - should be dynamic
      'name': userName,
      'chit_id': chitId,
      'doc_type': '1', // Document type - consider making this dynamic if multiple types
      'cus_id': userId,
    };
  }

  /// Validates if required documents are uploaded before initiating the upload process.
  void _validateAndUpload() {
    if (mounted) { // Added mounted check
      setState(() {
        _aadharError = null;
        _panError = null;
      });
    }

    bool isValid = true;
    if (_uploadedFiles["aadharFront"] == null || _uploadedFiles["aadharBack"] == null) {
      if (mounted) { // Added mounted check
        setState(() {
          _aadharError = 'Please upload both Aadhar card images.';
        });
      }
      isValid = false;
    }
    if (_uploadedFiles["panFront"] == null || _uploadedFiles["panBack"] == null) {
      if (mounted) { // Added mounted check
        setState(() {
          _panError = 'Please upload both PAN card images.';
        });
      }
      isValid = false;
    }

    if (isValid) {
      _uploadKycDocuments();
    } else {
      // Show SnackBar for missing documents
      if (mounted) { // Added mounted check
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please upload all required Aadhar and PAN images.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  /// Uploads the KYC documents to the server using HTTP POST.
  /// This function uses a simple http.post request,
  /// assuming the backend expects a URL/identifier for files, not raw file data.
  Future<void> _uploadKycDocuments() async {
    if (_isUploading) return;

    if (mounted) {
      setState(() {
        _isUploading = true;
      });
    }

    final uri = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    final userFields = await _getUserFields();

    // IMPORTANT: This line assumes your backend expects a URL/path to the file,
    // NOT the actual file content. If your backend expects binary file data,
    // you MUST use http.MultipartRequest instead of http.post.
    // For this example, we proceed with the provided http.post structure.
    userFields['file'] = 'https://chitsoft.in/wapp/uploads/documets';

    try {
      final response = await http.post(uri, body: userFields);
      debugPrint('KYC upload response: ${response.body}'); // Use debugPrint for development logs

      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }

      if (response.statusCode == 200 && response.body.contains('success')) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('kycUploaded', true);
        await prefs.setString('kycUploadDate', DateTime.now().toIso8601String());
        debugPrint('🎉 KYC upload status saved to local storage via http.post success!');

        if (mounted) {
          setState(() {
            _kycUploaded = true; // Update UI to show "Documents Submitted"
          });
          _showSuccessDialog();
        }
      } else {
        debugPrint('❌ Upload failed: ${response.body}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Upload failed: ${response.body}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } on SocketException catch (e) {
      debugPrint('❌ Network error during upload: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Network error: Please check your internet connection."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } on http.ClientException catch (e) {
      debugPrint('❌ HTTP client error during upload: ${e.message}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Upload error: ${e.message}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Unexpected error during upload: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("An unexpected error occurred during upload: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  /// Shows a success dialog after successful document submission.
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 16),
            Text(
              "Submitted!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.green),
            ),
          ],
        ),
      ),
    );
    // Dismiss the dialog after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Define the common gradient for GradientText widgets


    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          'Verification',
          style: GoogleFonts.inriaSans(color: Colors.white),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        actions: [
          GestureDetector(
            onTap: () async {
              const String whatsappNumber = "+919944000954";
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
          SizedBox(width: 10.w),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 20.h),
        child: _kycUploaded
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 50.h),
              GradientText(
                text: "Documents Submitted",

              ),
              SizedBox(height: 30.h),
              GestureDetector(
                onTap: () {
                  if (mounted) {
                    setState(() {
                      _kycUploaded = false;
                      // Clear uploaded files if re-uploading
                      _uploadedFiles.updateAll((key, value) => null);
                      // Clear any previous errors
                      _aadharError = null;
                      _panError = null;
                    });
                  }
                },
                child: Container(
                  width: 150.w,
                  height: 44.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22.r),
                    gradient: LinearGradient(
                      colors: [Colors.green.shade300, Colors.green.shade700],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "Re-upload",
                    style: GoogleFonts.inriaSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "KYC Documents",
              style: GoogleFonts.inriaSans(color: Colors.white, fontSize: 18.sp),
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                GradientText(text: "Aadhar Card", ),
                SizedBox(width: 20.w),
                if (_uploadedFiles["aadharFront"] != null && _uploadedFiles["aadharBack"] != null)
                  const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
            if (_aadharError != null)
              Padding(
                padding: EdgeInsets.only(left: 12.w, bottom: 8.h),
                child: Text(
                  _aadharError!,
                  style: TextStyle(color: Colors.red, fontSize: 12.sp),
                ),
              ),
            Row(children: [_uploadTile("aadharFront"), _uploadTile("aadharBack")]),
            SizedBox(height: 20.h),
            Row(
              children: [
                GradientText(text: "Pan Card", ),
                SizedBox(width: 20.w),
                if (_uploadedFiles["panFront"] != null && _uploadedFiles["panBack"] != null)
                  const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
            if (_panError != null)
              Padding(
                padding: EdgeInsets.only(left: 12.w, bottom: 8.h),
                child: Text(
                  _panError!,
                  style: TextStyle(color: Colors.red, fontSize: 12.sp),
                ),
              ),
            Row(children: [_uploadTile("panFront"), _uploadTile("panBack")]),
            SizedBox(height: 20.h),
            Text(
              "Other Documents",
              style: GoogleFonts.inriaSans(color: Colors.white, fontSize: 18.sp),
            ),
            SizedBox(height: 10.h),
            GradientText(text: "Salary Slip", ),
            Row(children: [_uploadTile("salarySlip")]),
            SizedBox(height: 20.h),
            Row(
              children: [
                GradientText(text: "Vote ID",),
                SizedBox(width: 96.w),
                GradientText(text: "Live Image", ),
              ],
            ),
            Row(
              children: [
                _uploadTile("voterID"),
                SizedBox(width: 70.w),
                _uploadTile("liveImage", useCamera: true),
              ],
            ),
            SizedBox(height: 30.h),
            Align(
              alignment: Alignment.center,
              child: SizedBox(
                height: 44.h,
                width: 300.w,
                child: GradientColoredButton(
                  onTap: _validateAndUpload,
                  child: _isUploading
                      ? SizedBox(
                    width: 24.w,
                    height: 24.h,
                    child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                  )
                      : FlutterCustomText(
                    text: 'Submit',
                    color: AppColors().blackColor,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}