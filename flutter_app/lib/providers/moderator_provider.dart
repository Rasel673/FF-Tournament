import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../data/models/moderator_models.dart';
import '../data/models/tournament_model.dart';

class ModeratorProvider extends ChangeNotifier {
  final ApiClient apiClient;

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;

  ModeratorStatusModel? _status;
  List<TournamentModel> _moderatorTournaments = [];
  ModeratorEarningsModel? _earnings;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  ModeratorStatusModel? get status => _status;
  List<TournamentModel> get moderatorTournaments => _moderatorTournaments;
  ModeratorEarningsModel? get earnings => _earnings;

  ModeratorProvider({required this.apiClient});

  Future<void> fetchStatus() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(ApiEndpoints.moderatorStatus);
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data != null) {
        _status = ModeratorStatusModel.fromJson(data);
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

  Future<bool> apply({String? note}) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post(
        ApiEndpoints.moderatorApply,
        data: {if (note != null && note.isNotEmpty) 'note': note},
      );

      _successMessage = response.data['message'] ?? 'Application submitted to admin for approval!';
      await fetchStatus();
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

  Future<bool> applyModerator({String? note}) => apply(note: note);

  Future<void> fetchTournaments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(ApiEndpoints.moderatorTournaments);
      final data = response.data['data'] as List?;
      if (data != null) {
        _moderatorTournaments = data.map((t) => TournamentModel.fromJson(t)).toList();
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

  Future<void> fetchModeratorTournaments() => fetchTournaments();

  Future<bool> createTournament(Map<String, dynamic> data) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post(
        ApiEndpoints.moderatorCreateTournament,
        data: data,
      );

      _successMessage = response.data['message'] ?? 'Tournament arranged successfully!';
      await fetchTournaments();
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

  Future<bool> updateRoomDetails(int tournamentId, String roomId, String roomPassword) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.put(
        ApiEndpoints.moderatorRoom(tournamentId),
        data: {
          'room_id': roomId,
          'room_password': roomPassword,
        },
      );

      _successMessage = response.data['message'] ?? 'Room details updated and push notification sent!';
      await fetchTournaments();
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

  Future<bool> submitResults(int tournamentId, List<Map<String, dynamic>> results, {String? note}) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post(
        ApiEndpoints.moderatorResults(tournamentId),
        data: {
          'results': results,
          if (note != null) 'result_note': note,
        },
      );

      _successMessage = response.data['message'] ?? 'Results submitted for admin approval!';
      await fetchTournaments();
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

  Future<void> fetchEarnings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(ApiEndpoints.moderatorEarnings);
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data != null) {
        _earnings = ModeratorEarningsModel.fromJson(data);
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

  Future<bool> withdrawCommission(int amount, String method, String accountNumber) async {
    _isSubmitting = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post(
        ApiEndpoints.moderatorWithdraw,
        data: {
          'amount': amount,
          'method': method,
          'account_number': accountNumber,
        },
      );

      _successMessage = response.data['message'] ?? 'Moderator withdrawal request submitted!';
      await fetchEarnings();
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
}
