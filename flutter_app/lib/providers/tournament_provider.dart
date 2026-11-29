import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../data/models/tournament_model.dart';

class TournamentProvider extends ChangeNotifier {
  final ApiClient apiClient;

  bool _isLoading = false;
  bool _isJoining = false;
  String? _errorMessage;
  String? _joinSuccessMessage;
  List<TournamentModel> _tournaments = [];
  TournamentModel? _selectedTournament;
  String _currentFilter = 'all'; // all, active, upcoming, completed

  bool get isLoading => _isLoading;
  bool get isJoining => _isJoining;
  String? get errorMessage => _errorMessage;
  String? get joinSuccessMessage => _joinSuccessMessage;
  List<TournamentModel> get tournaments => _tournaments;
  TournamentModel? get selectedTournament => _selectedTournament;
  String get currentFilter => _currentFilter;

  TournamentProvider({required this.apiClient});

  void setFilter(String filter) {
    if (_currentFilter == filter) return;
    _currentFilter = filter;
    fetchTournaments(status: filter == 'all' ? null : filter);
  }

  Future<void> fetchTournaments({String? status, int? categoryId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final query = <String, dynamic>{};
      if (status != null && status != 'all') {
        query['status'] = status;
      }
      if (categoryId != null) {
        query['category_id'] = categoryId;
      }

      final response = await apiClient.get(
        ApiEndpoints.tournaments,
        queryParameters: query,
      );

      final data = response.data['data'] as List?;
      if (data != null) {
        _tournaments = data.map((t) => TournamentModel.fromJson(t)).toList();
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

  Future<void> fetchTournamentDetail(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(ApiEndpoints.tournamentDetail(id));
      final data = response.data['data'] ?? response.data;
      if (data != null) {
        _selectedTournament = TournamentModel.fromJson(data);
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

  Future<bool> joinTournament(int id) async {
    _isJoining = true;
    _errorMessage = null;
    _joinSuccessMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post(ApiEndpoints.joinTournament(id));
      final data = response.data['data'] ?? response.data;
      if (data != null) {
        _selectedTournament = TournamentModel.fromJson(data);
      }
      _joinSuccessMessage = 'Successfully joined tournament! Good luck, warrior.';
      // Refresh list
      fetchTournaments(status: _currentFilter == 'all' ? null : _currentFilter);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isJoining = false;
      notifyListeners();
    }
  }
}
