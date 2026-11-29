import 'payment_method_model.dart';
import 'transaction_model.dart';

class WalletModel {
  final int balance;
  final int minDeposit;
  final int minWithdraw;
  final List<PaymentMethodModel> paymentMethods;
  final List<TransactionModel> recentTransactions;

  WalletModel({
    required this.balance,
    required this.minDeposit,
    required this.minWithdraw,
    required this.paymentMethods,
    required this.recentTransactions,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    final pmList = <PaymentMethodModel>[];
    if (json['payment_methods'] is List) {
      for (final pm in json['payment_methods']) {
        if (pm is Map<String, dynamic>) {
          pmList.add(PaymentMethodModel.fromJson(pm));
        }
      }
    }

    final txList = <TransactionModel>[];
    if (json['recent_transactions'] is List) {
      for (final tx in json['recent_transactions']) {
        if (tx is Map<String, dynamic>) {
          txList.add(TransactionModel.fromJson(tx));
        }
      }
    }

    int toInt(dynamic v, [int fallback = 0]) =>
        v is num ? v.toInt() : (int.tryParse('${v ?? ''}') ?? fallback);

    return WalletModel(
      balance: toInt(json['balance']),
      minDeposit: toInt(json['min_deposit'], 10),
      minWithdraw: toInt(json['min_withdraw'], 50),
      paymentMethods: pmList,
      recentTransactions: txList,
    );
  }
}
