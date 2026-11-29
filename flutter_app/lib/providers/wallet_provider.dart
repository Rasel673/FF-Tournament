import 'dart:io';
import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../data/models/payment_method_model.dart';
import '../data/models/transaction_model.dart';
import '../data/models/wallet_model.dart';

class WalletProvider extends ChangeNotifier {
  final ApiClient apiClient;

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;
  WalletModel? _wallet;
  List<TransactionModel> _transactions = [];

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  WalletModel? get wallet => _wallet;
  int get balance => _wallet?.balance ?? 0;
  int get minDeposit => _wallet?.minDeposit ?? 10;
  int get minWithdraw => _wallet?.minWithdraw ?? 50;
  List<PaymentMethodModel> get paymentMethods => _wallet?.paymentMethods ?? [];
  List<TransactionModel> get recentTransactions => _wallet?.recentTransactions ?? [];
  List<TransactionModel> get transactions => _transactions.isNotEmpty ? _transactions : recentTransactions;

  WalletProvider({required this.apiClient});

  void clearWallet() {
    _wallet = null;
    _transactions = [];
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<void> fetchWallet() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(ApiEndpoints.wallet);
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data != null) {
        _wallet = WalletModel.fromJson(data);
      }
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deposit({
    required int amount,
    required String method,
    required String trxId,
    String? accountNumber,
    File? screenshot,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      if (screenshot != null) {
        await apiClient.uploadFile(
          ApiEndpoints.deposit,
          fields: {
            'amount': amount,
            'method': method,
            'trx_id': trxId,
            if (accountNumber != null) 'account_number': accountNumber,
          },
          fileKey: 'screenshot',
          file: screenshot,
        );
      } else {
        await apiClient.post(
          ApiEndpoints.deposit,
          data: {
            'amount': amount,
            'method': method,
            'trx_id': trxId,
            if (accountNumber != null) 'account_number': accountNumber,
          },
        );
      }

      _successMessage = 'Deposit request submitted successfully! Admin will verify and credit your balance shortly.';
      await fetchWallet();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> withdraw({
    required int amount,
    required String method,
    required String accountNumber,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await apiClient.post(
        ApiEndpoints.withdraw,
        data: {
          'amount': amount,
          'method': method,
          'account_number': accountNumber,
        },
      );

      _successMessage = 'Withdrawal request submitted! Funds will be sent to your account upon review.';
      await fetchWallet();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> fetchTransactions({String? type}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final query = <String, dynamic>{};
      if (type != null && type != 'all') {
        query['type'] = type;
      }
      final response = await apiClient.get(
        ApiEndpoints.transactions,
        queryParameters: query,
      );
      final data = response.data['data'] as List?;
      if (data != null) {
        _transactions = data.map((item) => TransactionModel.fromJson(item)).toList();
      }
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
