import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../../utils/flutter_custom_text.dart';
import '../../utils/gradient_coloured_button.dart';
import '../../utils/gradient_text.dart';

class Ac_Details extends StatefulWidget {
  @override
  _Ac_DetailsState createState() => _Ac_DetailsState();
}

class _Ac_DetailsState extends State<Ac_Details> {
  late DataGridController _dataGridController;
  late List<PassBookData> _passBookData;
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();
  TextEditingController userIdController = TextEditingController();
  bool isLoading = false;

  final Color primaryColor = const Color(0xFFD9AB07);
  final Color lightColor = const Color(0xFFFFF2C5);

  @override
  void initState() {
    super.initState();
    _dataGridController = DataGridController();
    _passBookData = [];
    getCustomer();
    fetchUserIds();
  }

  String name = '';
  String id = '';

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
        setState(() {
          name = userDetails['name']?.toString() ?? 'Unknown';
          id = userDetails['cus_id']?.toString() ?? '0';
        });
      }
      if (result['error'] == true && result['error_msg'] != null) {
        // Handle error message if needed
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Server error: ${response.statusCode}")),
      );
      setState(() {
        name = 'Unknown';
        id = 'null';
      });
    }
  }

  List<int> userIds = [];
  int? selectedUserId;

  Future<void> fetchUserIds() async {
    final prefs = await SharedPreferences.getInstance();
    final response = await http.post(
      Uri.parse('https://chitsoft.in/wapp/api/m_api/'),
      body: {
        "type": "1118",
        "cid": "98387658",
        "ln": "34424",
        "lt": "3523242",
        "device_id": "24424",
        "led_id": prefs.get('customer_id'),  //prefs.get('customer_id')
      },
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final data = jsonData['data'] as List<dynamic>;
      final ids = data.map<int>((item) => item['id'] as int).toList();

      setState(() {
        userIds = ids;
        if (userIds.isNotEmpty) {
          selectedUserId = userIds.first;
          userIdController.text = selectedUserId.toString();
        } else {
          userIdController.text = 'No ID';
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load user IDs')),
      );
      setState(() {
        userIdController.text = 'No ID';
      });
    }
  }

  Future<void> fetchPassBookData() async {
    setState(() {
      isLoading = true;
      _passBookData = [];
    });

    final fromDate = startDateController.text;
    final toDate = endDateController.text;
    final userId = userIdController.text;

    if (fromDate.isEmpty || toDate.isEmpty || userId.isEmpty || userId == 'No ID') {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please fill all fields (User ID, Start & End date)'),
      ));
      return;
    }

    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    final body = {
      'cid': '98387658',
      'type': '1117',
      'ln': '34424',
      'lt': '3523242',
      'device_id': '24424',
      'chit_id': userId,
      'date': '$fromDate to $toDate',
    };

    try {
      final response = await http.post(url, body: body);
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print(userId);
        print(jsonData);
        final List<dynamic> data = jsonData['data'] ?? [];

        setState(() {
          _passBookData = data.asMap().entries.map((entry) {
            return PassBookData.fromJson(entry.value, entry.key);
          }).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: ${response.statusCode}'),
        ));
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Something went wrong!'),
      ));
    }
  }

  Future<void> generatePdfAndSave() async {
    if (_passBookData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No data to download')),
      );
      return;
    }

    final pdf = pw.Document();

    final font = pw.Font.ttf(await rootBundle.load('assets/Roboto-Regular.ttf'));
    final boldFont = pw.Font.ttf(await rootBundle.load('assets/Roboto-Bold.ttf'));

    // Load image as MemoryImage
    final imageBytes = await rootBundle.load('assets/logoo.png');
    final image = pw.MemoryImage(imageBytes.buffer.asUint8List());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          pw.Center(
            child: pw.Row(

                children: [
                  pw.Image(image, height: 80),
                  pw.SizedBox(width: 10.w),

                  pw.Column(
                      mainAxisAlignment: pw.MainAxisAlignment.start,
                      children: [
                        pw.SizedBox(width: 5),
                        pw.Text('BACKBONE CHIT FUNDS PRIVATE LIMITED', style: pw.TextStyle(font: boldFont, fontSize: 18,fontWeight: pw.FontWeight.bold)),
                        pw.Text('No.7/1,East Arokiasamy,', style: pw.TextStyle(font: boldFont, fontSize: 14)),
                        pw.Text('Road,R.S.Puram,Coimbatore-641002.', style: pw.TextStyle(font: boldFont, fontSize: 14)),
                        pw.Text('Contact : 9629563424', style: pw.TextStyle(font: boldFont, fontSize: 14)),

                      ]),


                ]),// Adjust size as needed
          ),
          pw.SizedBox(height: 5),
          pw.Text('PassBook Report', style: pw.TextStyle(font: boldFont, fontSize: 18)),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headers: [
              'S.No',
              'Date',
              'Trans. No',
              'Trans. Name',
              'Credit',
              'Debit',
              'balance'
            ],
            data: _passBookData.map((e) => [
              e.sno.toString(),
              e.date ?? '',
              e.transNo.toString(),
              e.transName ?? '',
              e.credit.toStringAsFixed(2),
              e.debit.toStringAsFixed(2),
              e.amount.toStringAsFixed(2),
            ]).toList(),
            headerStyle: pw.TextStyle(font: boldFont),
            cellStyle: pw.TextStyle(font: font, fontSize: 10),
            cellAlignment: pw.Alignment.center,
            headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
          ),
        ],
      ),
    );

    try {
      final fileName = 'Passbook_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final directory = await getExternalStorageDirectory();
      final file = File('${directory!.path}/$fileName');

      await file.writeAsBytes(await pdf.save());

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("PDF saved to ${file.path}")),
      );

      await OpenFile.open(file.path);
    } catch (e) {
      print("Failed to save PDF: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save PDF: $e")),
      );
    }
  }


  Future<void> _sharePdf() async {
    if (_passBookData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No data to share')),
      );
      return;
    }

    try {
      // Generate the PDF (similar to generatePdfAndSave)
      final pdf = pw.Document();

      final font = pw.Font.ttf(await rootBundle.load('assets/Roboto-Regular.ttf'));
      final boldFont = pw.Font.ttf(await rootBundle.load('assets/Roboto-Bold.ttf'));

      // Load image as MemoryImage
      final imageBytes = await rootBundle.load('assets/logoo.png');
      final image = pw.MemoryImage(imageBytes.buffer.asUint8List());

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) => [
            pw.Center(
              child: pw.Row(

                  children: [
                    pw.Image(image, height: 80),
                    pw.SizedBox(width: 10.w),
                    pw.Column(
                        mainAxisAlignment: pw.MainAxisAlignment.start,
                        children: [
                          pw.SizedBox(width: 5),
                          pw.Text('BACKBONE CHIT FUNDS PRIVATE LIMITED', style: pw.TextStyle(font: boldFont, fontSize: 18,fontWeight: pw.FontWeight.bold)),
                          pw.Text('No.7/1,East Arokiasamy,', style: pw.TextStyle(font: boldFont, fontSize: 14)),
                          pw.Text('Road,R.S.Puram,Coimbatore-641002.', style: pw.TextStyle(font: boldFont, fontSize: 14)),
                          pw.Text('Contact : 9629563424', style: pw.TextStyle(font: boldFont, fontSize: 14)),

                        ]),


                  ]),// Adjust size as needed
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              'PassBook Report',
              style: pw.TextStyle(font: boldFont, fontSize: 18),
            ),
            pw.SizedBox(height: 10),
            pw.Table.fromTextArray(
              headers: [
                'S.No',
                'Date',
                'Trans. No',
                'Trans. Name',
                'Credit',
                'Debit',
                'Amount'
              ],
              data: _passBookData.map((e) => [
                e.sno.toString(),
                e.date ?? '',
                e.transNo.toString(),
                e.transName ?? '',
                e.credit.toStringAsFixed(2),
                e.debit.toStringAsFixed(2),
                e.amount.toStringAsFixed(2),
              ]).toList(),
              headerStyle: pw.TextStyle(font: boldFont),
              cellStyle: pw.TextStyle(font: font, fontSize: 10),
              cellAlignment: pw.Alignment.center,
              headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
            ),
          ],
        ),
      );

      // Save the PDF to a temporary file
      final fileName = 'Passbook_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final directory = await getTemporaryDirectory(); // Use temporary directory for sharing
      final file = File('${directory.path}/$fileName');

      await file.writeAsBytes(await pdf.save());

      // Share the PDF
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Passbook Report',
        subject: 'Passbook Report PDF',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF shared successfully')),
      );
    } catch (e) {
      print("Failed to share PDF: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to share PDF: $e")),
      );
    }
  }





  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.black,
            elevation: 0,
            iconTheme: IconThemeData(color: primaryColor),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back, color: primaryColor),
            ),
            title: GradientText(
              text: 'Passbook',
              fontSize: 20.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          'Name:',
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                        ),
                      ),
                      Expanded(
                        child: GradientText(
                          text: name,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          'Chit ID:',
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: TextFormField(
                            controller: userIdController,
                            readOnly: true,
                            style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                            decoration: _goldenInputDecoration('No Chit Id')
                                .copyWith(
                              suffixIcon: userIds.isNotEmpty
                                  ? Icon(Icons.arrow_drop_down, color: primaryColor)
                                  : null,
                            ),
                            onTap: userIds.isNotEmpty
                                ? () async {
                              final selected = await showMenu<int>(
                                context: context,
                                position: RelativeRect.fromLTRB(
                                  100,
                                  200,
                                  100,
                                  0,
                                ),
                                items: userIds.map((id) {
                                  return PopupMenuItem<int>(
                                    value: id,
                                    child: Text(
                                      id.toString(),
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                color: Colors.black,
                              );
                              if (selected != null) {
                                setState(() {
                                  selectedUserId = selected;
                                  userIdController.text = selected.toString();
                                });
                              }
                            }
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          'From:',
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: TextFormField(
                            controller: startDateController,
                            readOnly: true,
                            style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                            decoration: _dateInputDecoration("Start Date"),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                startDateController.text = DateFormat('yyyy-MM-dd').format(picked);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          'End:',
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: TextFormField(
                            controller: endDateController,
                            readOnly: true,
                            style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                            decoration: _dateInputDecoration("End Date"),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                endDateController.text = DateFormat('yyyy-MM-dd').format(picked);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GradientColoredButton(
                      height: 40,
                      width: 160,
                      onTap: fetchPassBookData,
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          FlutterCustomText(
                            text: 'Fetch Data',
                            color: Colors.black,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator(color: primaryColor))
                  : _passBookData.isEmpty
                  ? Center(
                child: Text(
                  'No Data',
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                ),
              )
                  : SfDataGrid(
                source: PassBookDataSource(_passBookData),
                columns: _buildGridColumns(),
                controller: _dataGridController,
                gridLinesVisibility: GridLinesVisibility.both,
                headerGridLinesVisibility: GridLinesVisibility.both,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GradientColoredButton(
                    height: 45,
                    width: 140,
                    onTap: generatePdfAndSave,
                    borderRadius: BorderRadius.circular(10),
                    child: FlutterCustomText(text: 'Download', color: Colors.black, fontSize: 16),
                  ),
                  SizedBox(width: 16),
                  GradientColoredButton(
                    height: 45,
                    width: 140,
                    onTap: _sharePdf,
                    borderRadius: BorderRadius.circular(10),
                    child: FlutterCustomText(text: 'Share PDF', color: Colors.black, fontSize: 16),
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _goldenInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(color: Colors.grey),
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primaryColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primaryColor),
      ),
    );
  }

  InputDecoration _dateInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      suffixIcon: Icon(Icons.calendar_today, color: primaryColor),
      contentPadding: EdgeInsets.symmetric(horizontal: 12),
      isDense: true,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primaryColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
    );
  }

  List<GridColumn> _buildGridColumns() {
    return [
      'sno',
      'date',
      'transNo',
      'transName',
      'credit',
      'debit',
      'amount'
    ].map((col) => GridColumn(
      columnName: col,
      label: Center(
        child: Text(
          _formatColumnName(col),
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 14, color: Colors.white),
        ),
      ),
    )).toList();
  }

  String _formatColumnName(String col) {
    switch (col) {
      case 'sno':
        return 'S.No';
      case 'date':
        return 'Date';
      case 'transNo':
        return 'Trans. No';
      case 'transName':
        return 'Trans. Name';
      case 'credit':
        return 'Credit';
      case 'debit':
        return 'Debit';
      case 'amount':
        return 'Balance';
      default:
        return col;
    }
  }
}

class PassBookData {
  PassBookData({
    required this.sno,
    required this.date,
    required this.transNo,
    required this.transName,
    required this.amount,
    required this.credit,
    required this.debit,
  });

  final int sno;
  final String? date;
  final int transNo;
  final String? transName;
  final double amount;
  final double credit;
  final double debit;

  factory PassBookData.fromJson(Map<String, dynamic> json, int index) {
    return PassBookData(
      sno: index + 1,
      date: json['date']?.toString() ?? '',
      transNo: json['trans_no'] ?? 0,
      transName: json['trans_name']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0.0') ?? 0.0,
      credit: double.tryParse(json['credit']?.toString() ?? '0.0') ?? 0.0,
      debit: double.tryParse(json['debit']?.toString() ?? '0.0') ?? 0.0,
    );
  }
}

class PassBookDataSource extends DataGridSource {
  PassBookDataSource(List<PassBookData> data) {
    dataGridRows = data.map((e) => DataGridRow(cells: [
      DataGridCell<int>(columnName: 'sno', value: e.sno),
      DataGridCell<String>(columnName: 'date', value: e.date ?? ''),
      DataGridCell<int>(columnName: 'transNo', value: e.transNo),
      DataGridCell<String>(columnName: 'transName', value: e.transName ?? ''),
      DataGridCell<double>(columnName: 'credit', value: e.credit),
      DataGridCell<double>(columnName: 'debit', value: e.debit),
      DataGridCell<double>(columnName: 'amount', value: e.amount),
    ])).toList();
  }

  List<DataGridRow> dataGridRows = [];

  @override
  List<DataGridRow> get rows => dataGridRows;

  @override
  DataGridRowAdapter? buildRow(DataGridRow row) {
    return DataGridRowAdapter(
      cells: row.getCells().map((cell) {
        return Center(
          child: Text(
            cell.columnName == 'amount' || cell.columnName == 'credit' || cell.columnName == 'debit'
                ? cell.value.toStringAsFixed(2)
                : cell.value.toString(),
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
        );
      }).toList(),
    );
  }
}