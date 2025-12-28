import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_selector/file_selector.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:image_picker/image_picker.dart';

class UpdateOfflinePayment extends StatefulWidget {
  const UpdateOfflinePayment({super.key});

  @override
  State<UpdateOfflinePayment> createState() => _UpdateOfflinePaymentState();
}

class _UpdateOfflinePaymentState extends State<UpdateOfflinePayment> {
  final _accountController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _paymentType;
  DateTime? _paidDate;
  String? _fileName;

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paidDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    setState(() {
      _paidDate = picked;
    });
  }

  Future<void> _pickFile() async {
    final XFile? file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: 'Images and PDF',
          extensions: ['jpeg', 'jpg', 'png', 'pdf'],
        ),
      ],
    );

    if (file != null) {
      final int sizeInBytes = await file.length();
      if (sizeInBytes <= 2 * 1024 * 1024) {
        setState(() {
          _fileName = file.name;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("File must be ≤ 2MB", style: GoogleFonts.inter()),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Update Payment',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_sharp,
            size: 15,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: Colors.black,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/background.png', fit: BoxFit.cover),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.95,
                  constraints: BoxConstraints(maxWidth: 500),
                  margin: const EdgeInsets.symmetric(vertical: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bank Account Number",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      TextField(
                        controller: _accountController,
                        decoration: InputDecoration(
                          hintText: 'Enter',
                          hintStyle: GoogleFonts.inter(),
                          border: const OutlineInputBorder(),
                        ),
                        style: GoogleFonts.inter(),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Payment Type",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        hint: Text("Select", style: GoogleFonts.inter()),
                        value: _paymentType,
                        items:
                        ['Cash', 'Cheque', 'UPI', 'Bank Transfer']
                            .map(
                              (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e, style: GoogleFonts.inter()),
                          ),
                        )
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            _paymentType = val;
                          });
                        },
                        style: GoogleFonts.inter(color: Colors.black),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Paid Amount",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Enter amount',
                          hintStyle: GoogleFonts.inter(),
                          border: const OutlineInputBorder(),
                        ),
                        style: GoogleFonts.inter(),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Paid Date",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      GestureDetector(
                        onTap: _pickDate,
                        child: AbsorbPointer(
                          child: TextFormField(
                            decoration: InputDecoration(
                              hintText:
                              _paidDate == null
                                  ? 'Select date'
                                  : '${_paidDate!.day}/${_paidDate!.month}/${_paidDate!.year}',
                              hintStyle: GoogleFonts.inter(),
                              border: const OutlineInputBorder(),
                              suffixIcon: const Icon(Icons.calendar_today),
                            ),
                            style: GoogleFonts.inter(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Note",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      TextField(
                        controller: _noteController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Write details or remarks here!',
                          hintStyle: GoogleFonts.inter(),
                          border: const OutlineInputBorder(),
                        ),
                        style: GoogleFonts.inter(),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Attach file (jpeg, pdf, png, jpg only)",
                        style: GoogleFonts.inter(color: Colors.blueGrey),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: _fileName ?? '',
                                hintStyle: GoogleFonts.inter(),
                                border: const OutlineInputBorder(),
                              ),
                              style: GoogleFonts.inter(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: _pickFile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[300],
                              foregroundColor: Colors.black,
                            ),
                            child: Text(
                              'Choose file',
                              style: GoogleFonts.inter(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Maximum 2 MB only',
                        style: GoogleFonts.inter(fontSize: 12),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            // Validate required fields
                            if (_accountController.text.isEmpty ||
                                _amountController.text.isEmpty ||
                                _paymentType == null ||
                                _paidDate == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "Please fill all required fields",
                                    style: GoogleFonts.inter(),
                                  ),
                                ),
                              );
                              return;
                            }

                            final url = Uri.parse(
                              'https://chitsoft.in/wapp/api/m_api/',
                            );
                            final response = await http.post(
                              url,
                              body: {
                                'type': '1114',
                                'paid_date':
                                _paidDate!.toIso8601String().split('T')[0],
                                'bank_ac_name': _accountController.text,
                                'amount': _amountController.text,
                                'file': _fileName ?? '',
                                'remark': _noteController.text,
                                'lt': '145',
                                'ln': '145',
                                'device_id': '12',
                                'cid': '95686783',
                                'payment_type': _paymentType ?? '',
                              },
                            );

                            if (!mounted) return;

                            if (response.statusCode == 200) {
                              final data = json.decode(response.body);
                              if (data['response'] != null &&
                                  data['response']['status'] == 'success') {
                               ///
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      data['response']?['message'] ??
                                          'Failed to save',
                                      style: GoogleFonts.inter(),
                                    ),
                                  ),
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Server error:  ${response.statusCode}',
                                    style: GoogleFonts.inter(),
                                  ),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color.fromRGBO(3, 80, 198, 1),
                                  Color.fromRGBO(9, 20, 50, 1),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              child: Text(
                                "Save Details",
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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