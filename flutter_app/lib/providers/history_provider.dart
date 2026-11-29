import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../data/models/tournament_model.dart';
import '../data/models/transaction_model.dart';

class HistoryProvider extends ChangeNotifier {
  final ApiClient apiClient;

  bool _isLoadingMatches = false;
  bool _isLoadingTransactions = false;
  String? _errorMessage;
  List<TournamentModel> _playerMatches = [];
  List<TransactionModel> _transactions = [];
  String _transactionFilter = 'all'; // all, deposit, withdraw, tournament

  bool get isLoadingMatches => _isLoadingMatches;
  bool get isLoading => _isLoadingMatches;
  bool get isLoadingTransactions => _isLoadingTransactions;
  String? get errorMessage => _errorMessage;
  List<TournamentModel> get playerMatches => _playerMatches;
  List<TournamentModel> get matches => _playerMatches;
  List<TournamentModel> get historyItems => _playerMatches;
  List<TransactionModel> get transactions => _transactions;
  String get transactionFilter => _transactionFilter;

  int get totalMatches => _playerMatches.length;
  int get totalKills => _playerMatches.fold<int>(0, (sum, m) => sum + (m.playerKills ?? 0));
  double get totalEarnings => _playerMatches.fold<double>(0.0, (sum, m) => sum + ((m.playerPrize ?? 0.0).toDouble()));

  HistoryProvider({required this.apiClient});

  Future<void> fetchHistory() => fetchPlayerHistory();

  Future<void> fetchPlayerHistory() async {
    _isLoadingMatches = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(ApiEndpoints.playerHistory);
      final data = response.data['data'] as List?;
      if (data != null) {
        _playerMatches = data.map((item) => TournamentModel.fromJson(item)).toList();
      }
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingMatches = false;
      notifyListeners();
    }
  }

  void setTransactionFilter(String filter) {
    if (_transactionFilter == filter) return;
    _transactionFilter = filter;
    fetchTransactions(type: filter == 'all' ? null : filter);
  }

  Future<void> fetchTransactions({String? type}) async {
    _isLoadingTransactions = true;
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
      _isLoadingTransactions = false;
      notifyListeners();
    }
  }
}
