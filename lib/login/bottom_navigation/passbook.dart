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

// Assuming these are custom widgets in your project
import '../../constant/app_images.dart';
import '../../utils/flutter_custom_text.dart';
import '../../utils/gradient_coloured_button.dart';
import '../../utils/gradient_text.dart';

class PassBookPage extends StatefulWidget {
  @override
  _PassBookPageState createState() => _PassBookPageState();
}

class _PassBookPageState extends State<PassBookPage> {
  late DataGridController _dataGridController;
  late List<PassBookData> _passBookData;
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();
  TextEditingController userIdController = TextEditingController();

  final Color primaryColor = const Color(0xFFD9AB07);
  final Color lightColor = const Color(0xFFFFF2C5);

  String name = '';
  String id = '';

  @override
  void initState() {
    super.initState();
    _dataGridController = DataGridController();
    _passBookData = [];
    getCustomer();

  }
  void sharePassbookAsText() {
    if (_passBookData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No data to share')),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('📒 PassBook Report\n');
    buffer.writeln('Name: $name');
    buffer.writeln('Date: ${startDateController.text} to ${endDateController.text}');
    buffer.writeln('\nS.No | Date | Chit ID | Trans No | Type | Name | Amount');
    buffer.writeln('--------------------------------------------------------');

    for (var item in _passBookData) {
      buffer.writeln(
        '${item.sno} | ${item.date} | ${item.chitId} | ${item.transNo} | ${item.transType} | ${item.transName} | ₹${item.amount.toStringAsFixed(2)}',
      );
    }

    Share.share(buffer.toString(), subject: 'PassBook Report');
  }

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

    try {
      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        print('getCustomer response: $result');
        if (result.containsKey('User Details') && result['User Details'] != null) {
          final userDetails = result['User Details'];
          setState(() {
            name = userDetails['name']?.toString() ?? 'Unknown';
            id = userDetails['cus_id']?.toString() ?? '0';
            print('Customer ID: $id, Name: $name');

          });
        } else if (result['error'] == true && result['error_msg'] != null) {
          print('getCustomer error: ${result['error_msg']}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['error_msg'])),
          );
        }
      } else {
        print('getCustomer failed with status: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Server error: ${response.statusCode}')),
        );
        setState(() {
          name = 'Unknown';
          id = 'nul';
        });
      }
    } catch (e) {
      print('getCustomer exception: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch customer data: $e')),
      );
      setState(() {
        name = 'Unknown';
        id = 'null';
      });
    }
  }

  Future<void> fetchPassBookData() async {
    final fromDate = startDateController.text;
    final toDate = endDateController.text;


    if (fromDate.isEmpty || toDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill Start & End date')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final url = Uri.parse('https://chitsoft.in/wapp/api/m_api/');
    final body = {
      'cid': '98387658',
      'type': '1119',
      'ln': '34424',
      'lt': '3523242',
      'device_id': '24424',
      'led_id': prefs.get('customer_id'),  //prefs.get('customer_id')

      'date': '$fromDate to $toDate',
    };

    try {
      print('fetchPassBookData request body: $body');
      print(id);
      final response = await http.post(url, body: body);
      print('fetchPassBookData status: ${response.statusCode}');
      print('fetchPassBookData response: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print('Parsed JSON: $jsonData');

        if (jsonData['data'] == null || jsonData['data'].isEmpty) {
          print('No data returned from API');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No data found ')),
          );
          setState(() {
            _passBookData = [];
          });
          return;
        }

        setState(() {
          _passBookData = (jsonData['data'] as List<dynamic>).asMap().entries.map((entry) {
            print('Parsing entry: ${entry.value}');
            return PassBookData.fromJson(entry.value, entry.key);
          }).toList();
          print('PassBookData length: ${_passBookData.length}');
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${response.statusCode}')),
        );
        setState(() {
          _passBookData = [];
        });
      }
    } catch (e) {
      print('fetchPassBookData exception: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong: $e')),
      );
      setState(() {
        _passBookData = [];
      });
    }
  }


  Future<void> generatePdfAndSave() async {
    if (_passBookData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No data to download')),
      );
      return;
    }

    print('Generating PDF with ${_passBookData.length} entries');

    final pdf = pw.Document();

    // Load custom fonts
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
          pw.SizedBox(height: 10),
          pw.Text('Ledger Report', style: pw.TextStyle(font: boldFont, fontSize: 18)),

          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headers: [
              'S.No',
              'Date',
              'Chit ID',
              'Trans. No',
              'Trans. Type',
              'Trans. Name',
              'Amount',
            ],
            data: _passBookData.map((e) => [
              e.sno.toString(),
              e.date,
              e.chitId,
              e.transNo.toString(),
              e.transType.toString(),
              e.transName,
              e.amount.toStringAsFixed(2),
            ]).toList(),
            headerStyle: pw.TextStyle(font: boldFont, fontSize: 10),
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
      print('PDF saved to ${file.path}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF saved to ${file.path}')),
      );

      await OpenFile.open(file.path);
    } catch (e) {
      print('Failed to save PDF: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save PDF: $e')),
      );
    }
  }

  Future<void> sharePassbookPdf() async {
    if (_passBookData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No data to share')),
      );
      return;
    }

    print('Generating PDF for sharing with ${_passBookData.length} entries');

    final pdf = pw.Document();

    // Load custom fonts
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
          pw.SizedBox(height: 10),
          pw.Text('Ledger Report', style: pw.TextStyle(font: boldFont, fontSize: 18,)),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headers: [
              'S.No',
              'Date',
              'Chit ID',
              'Trans. No',
              'Trans. Type',
              'Trans. Name',
              'Amount',
            ],
            data: _passBookData.map((e) => [
              e.sno.toString(),
              e.date,
              e.chitId,
              e.transNo.toString(),
              e.transType.toString(),
              e.transName,
              e.amount.toStringAsFixed(2),
            ]).toList(),
            headerStyle: pw.TextStyle(font: boldFont, fontSize: 10),
            cellStyle: pw.TextStyle(font: font, fontSize: 10),
            cellAlignment: pw.Alignment.center,
            headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
          ),
        ],
      ),
    );

    try {
      // Save PDF to a temporary file
      final fileName = 'Passbook_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(await pdf.save());
      print('PDF saved to ${file.path} for sharing');

      // Share the PDF file
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'PassBook Report',
        text: 'Here is your PassBook Report from ${startDateController.text} to ${endDateController.text}',
      );


    } catch (e) {
      print('Failed to share PDF: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share PDF: $e')),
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
              text: 'Ledger statement',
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
                            decoration: _dateInputDecoration('Start Date'),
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
                            decoration: _dateInputDecoration('End Date'),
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
              child: _passBookData.isEmpty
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
                    onTap: sharePassbookPdf,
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
      'chitId',
      'transNo',
      'transType',
      'transName',
      'amount',
    ].map((col) => GridColumn(
      columnName: col,
      label: Center(
        child: Text(
          _formatColumnName(col),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: Colors.white,
          ),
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
      case 'chitId':
        return 'Chit ID';
      case 'transNo':
        return 'Trans. No';
      case 'transType':
        return 'Trans. Type';
      case 'transName':
        return 'Trans. Name';
      case 'amount':
        return 'Amount';
      default:
        return col;
    }
  }

  @override
  void dispose() {
    startDateController.dispose();
    endDateController.dispose();
    userIdController.dispose();
    _dataGridController.dispose();
    super.dispose();
  }
}

class PassBookData {
  PassBookData({
    required this.sno,
    required this.date,
    required this.chitId,
    required this.transNo,
    required this.transType,
    required this.transName,
    required this.amount,
  });

  final int sno;
  final String date;
  final String chitId;
  final int transNo;
  final int transType;
  final String transName;
  final double amount;

  factory PassBookData.fromJson(Map<String, dynamic> json, int index) {
    return PassBookData(
      sno: index + 1,
      date: json['date']?.toString() ?? '',
      chitId: json['chit_id']?.toString() ?? '-',
      transNo: int.tryParse(json['trans_no']?.toString() ?? '0') ?? 0,
      transType: int.tryParse(json['trans_type']?.toString() ?? '0') ?? 0,
      transName: json['trans_name']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0.0') ?? 0.0,
    );
  }
}

class PassBookDataSource extends DataGridSource {
  PassBookDataSource(List<PassBookData> data) {
    print('DataSource initialized with ${data.length} rows');
    dataGridRows = data.map((e) => DataGridRow(cells: [
      DataGridCell<int>(columnName: 'sno', value: e.sno),
      DataGridCell<String>(columnName: 'date', value: e.date),
      DataGridCell<String>(columnName: 'chitId', value: e.chitId),
      DataGridCell<int>(columnName: 'transNo', value: e.transNo),
      DataGridCell<int>(columnName: 'transType', value: e.transType),
      DataGridCell<String>(columnName: 'transName', value: e.transName),
      DataGridCell<double>(columnName: 'amount', value: e.amount),
    ])).toList();
    print('DataGridRows length: ${dataGridRows.length}');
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
            cell.value.toString(),
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
        );
      }).toList(),
    );
  }
}