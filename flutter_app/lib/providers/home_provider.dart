import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../data/models/banner_model.dart';
import '../data/models/category_model.dart';
import '../data/models/support_model.dart';
import '../data/models/tournament_model.dart';
import '../data/models/user_model.dart';

class HomeProvider extends ChangeNotifier {
  final ApiClient apiClient;

  bool _isLoading = false;
  String? _errorMessage;
  List<BannerModel> _banners = [];
  List<CategoryModel> _categories = [];
  List<TournamentModel> _tournaments = [];
  SupportModel? _support;
  UserModel? _user;
  String? _featuredGameTitle;
  String? _featuredGameSubtitle;
  String? _featuredGameIconUrl;
  String? _featuredGameImageUrl;
  String? _defaultTutorialImageUrl;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<BannerModel> get banners => _banners;
  List<CategoryModel> get categories => _categories;
  List<TournamentModel> get tournaments => _tournaments;
  List<TournamentModel> get featuredTournaments => _tournaments;
  SupportModel? get support => _support;
  UserModel? get user => _user;
  String get featuredGameTitle => _featuredGameTitle ?? 'Free Fire Matches';
  String get featuredGameSubtitle => _featuredGameSubtitle ?? 'JOIN THE BATTLE';
  String? get featuredGameIconUrl => _featuredGameIconUrl;
  String? get featuredGameImageUrl => _featuredGameImageUrl;
  String? get defaultTutorialImageUrl => _defaultTutorialImageUrl;

  HomeProvider({required this.apiClient});

  Future<void> ensureCategoriesLoaded() async {
    if (_categories.isNotEmpty) return;
    await _fetchPublicFallbacks();
  }

  Future<void> _fetchPublicFallbacks() async {
    try {
      final results = await Future.wait([
        apiClient.get(ApiEndpoints.banners),
        apiClient.get(ApiEndpoints.categories),
        apiClient.get(ApiEndpoints.tournaments),
        apiClient.get(ApiEndpoints.support),
      ]);

      final bannerRes = results[0].data;
      if (bannerRes is Map<String, dynamic>) {
        if (bannerRes['data'] is List) {
          _banners = (bannerRes['data'] as List)
              .map((b) => BannerModel.fromJson(b))
              .toList();
        }
        final fg = bannerRes['featured_game'];
        if (fg is Map<String, dynamic>) {
          _featuredGameTitle = fg['title'] as String?;
          _featuredGameSubtitle = fg['subtitle'] as String?;
          _featuredGameIconUrl = fg['icon_url'] as String?;
          _featuredGameImageUrl = fg['image_url'] as String?;
          _defaultTutorialImageUrl = fg['tutorial_image_url'] as String?;
        }
      }

      final catRes = results[1].data;
      if (catRes is Map<String, dynamic> && catRes['data'] is List) {
        _categories = (catRes['data'] as List)
            .map((c) => CategoryModel.fromJson(c))
            .toList();
      }

      final tournRes = results[2].data;
      if (tournRes is Map<String, dynamic> && tournRes['data'] is List) {
        _tournaments = (tournRes['data'] as List)
            .map((t) => TournamentModel.fromJson(t))
            .toList();
      }

      final supRes = results[3].data;
      if (supRes is Map<String, dynamic> && supRes['data'] is Map<String, dynamic>) {
        _support = SupportModel.fromJson(supRes['data']);
      }
    } catch (_) {
      // Keep any error state handled cleanly
    }
  }

  Future<void> fetchHomeData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(ApiEndpoints.home);
      final data = response.data['data'] as Map<String, dynamic>?;

      if (data != null) {
        if (data['user'] != null) {
          _user = UserModel.fromJson(data['user']);
        }

        if (data['banners'] is List) {
          _banners = (data['banners'] as List)
              .map((b) => BannerModel.fromJson(b))
              .toList();
        }

        if (data['categories'] is List) {
          _categories = (data['categories'] as List)
              .map((c) => CategoryModel.fromJson(c))
              .toList();
        }

        if (data['tournaments'] is List) {
          _tournaments = (data['tournaments'] as List)
              .map((t) => TournamentModel.fromJson(t))
              .toList();
        }

        if (data['support'] is Map<String, dynamic>) {
          _support = SupportModel.fromJson(data['support']);
        }

        final fg = data['featured_game'];
        if (fg is Map<String, dynamic>) {
          _featuredGameTitle = fg['title'] as String?;
          _featuredGameSubtitle = fg['subtitle'] as String?;
          _featuredGameIconUrl = fg['icon_url'] as String?;
          _featuredGameImageUrl = fg['image_url'] as String?;
          _defaultTutorialImageUrl = fg['tutorial_image_url'] as String?;
        }
      }
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
      // Fallback to public API endpoints so DB images load even if unauthenticated
      await _fetchPublicFallbacks();
    } catch (e) {
      _errorMessage = e.toString();
      await _fetchPublicFallbacks();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
