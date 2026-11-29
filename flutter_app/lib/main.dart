import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/constants/app_colors.dart';
import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/history_provider.dart';
import 'providers/home_provider.dart';
import 'providers/moderator_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/tournament_provider.dart';
import 'providers/wallet_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style for gaming dark theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.backgroundDark,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize persistent storage
  final storageService = StorageService();
  await storageService.init();

  // Initialize centralized API client
  final apiClient = ApiClient(storageService: storageService);

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storageService),
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            apiClient: apiClient,
            storageService: storageService,
          ),
        ),
        ChangeNotifierProvider<HomeProvider>(
          create: (_) => HomeProvider(apiClient: apiClient),
        ),
        ChangeNotifierProvider<TournamentProvider>(
          create: (_) => TournamentProvider(apiClient: apiClient),
        ),
        ChangeNotifierProvider<WalletProvider>(
          create: (_) => WalletProvider(apiClient: apiClient),
        ),
        ChangeNotifierProvider<HistoryProvider>(
          create: (_) => HistoryProvider(apiClient: apiClient),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(apiClient: apiClient),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(apiClient: apiClient),
        ),
        ChangeNotifierProvider<ModeratorProvider>(
          create: (_) => ModeratorProvider(apiClient: apiClient),
        ),
      ],
      child: const FFTournamentApp(),
    ),
  );
}

class FFTournamentApp extends StatelessWidget {
  const FFTournamentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _AppScrollBehavior(),
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Default to gaming dark theme
      routerConfig: AppRouter.router,
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}
