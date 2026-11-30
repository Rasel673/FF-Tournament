import 'package:intl/intl.dart';

class TransactionModel {
  final int id;
  final String type;
  final String title;
  final String amount;
  final int rawAmount;
  final String? method;
  final String status;
  final DateTime? createdAt;
  final String createdAtLabel;

  TransactionModel({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.rawAmount,
    this.method,
    required this.status,
    this.createdAt,
    required this.createdAtLabel,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    DateTime? dt;
    if (json['created_at'] != null) {
      dt = DateTime.tryParse(json['created_at'].toString());
    }

    final raw = json['amount'];
    int parsedAmt = 0;
    String displayAmt = '0 BDT';

    if (raw is num) {
      parsedAmt = raw.toInt();
      displayAmt = parsedAmt > 0 ? '+$parsedAmt BDT' : '$parsedAmt BDT';
    } else if (raw != null) {
      final str = raw.toString().trim();
      parsedAmt = int.tryParse(str.replaceAll(RegExp(r'[^0-9\-]'), '')) ?? 0;
      displayAmt = (str.contains('৳') || str.contains('BDT'))
          ? str
          : (parsedAmt > 0 && !str.startsWith('+') ? '+$str BDT' : '$str BDT');
    }

    final rawId = json['id'];
    final idVal = rawId is num ? rawId.toInt() : (int.tryParse('$rawId') ?? 0);

    return TransactionModel(
      id: idVal,
      type: json['type']?.toString() ?? 'deposit',
      title: json['title']?.toString() ?? 'Transaction',
      amount: displayAmt,
      rawAmount: parsedAmt,
      method: json['method']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      createdAt: dt,
      createdAtLabel: json['created_at_label']?.toString() ?? '',
    );
  }

  bool get isPositive => rawAmount > 0 || amount.startsWith('+');
  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';
  String get localTimeLabel => createdAt != null
      ? DateFormat('dd MMM, hh:mm a').format(createdAt!.toLocal())
      : createdAtLabel;
}
