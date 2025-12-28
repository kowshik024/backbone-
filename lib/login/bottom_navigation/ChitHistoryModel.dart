class ChitHistoryModel {
  final String month;
  final String chitValue;
  final int totalInst;
  final String auctionDate;
  final String paid;
  final String status;

  ChitHistoryModel({
    required this.month,
    required this.chitValue,
    required this.totalInst,
    required this.auctionDate,
    required this.paid,
    required this.status,
  });

  factory ChitHistoryModel.fromJson(Map<String, dynamic> json) {
    return ChitHistoryModel(
      month: json['month'],
      chitValue: json['Chit Value'],
      totalInst: json['No Ins'],
      auctionDate: json['Action Date'],
      paid: json['Paid Due'],
      status: json['status'],
    );
  }
}
