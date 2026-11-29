import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/otp_verification_screen.dart';
import '../../presentation/screens/main/main_nav_screen.dart';
import '../../presentation/screens/home/select_mode_screen.dart';
import '../../presentation/screens/matches/matches_screen.dart';
import '../../presentation/screens/matches/match_detail_screen.dart';
import '../../presentation/screens/wallet/deposit_screen.dart';
import '../../presentation/screens/wallet/withdraw_screen.dart';
import '../../presentation/screens/wallet/transaction_history_screen.dart';
import '../../presentation/screens/notifications/notifications_screen.dart';
import '../../presentation/screens/profile/edit_profile_screen.dart';
import '../../presentation/screens/profile/support_screen.dart';
import '../../presentation/screens/moderator/moderator_hub_screen.dart';
import '../../presentation/screens/moderator/apply_moderator_screen.dart';
import '../../presentation/screens/moderator/create_match_screen.dart';
import '../../presentation/screens/moderator/update_room_screen.dart';
import '../../presentation/screens/moderator/submit_results_screen.dart';
import '../../presentation/screens/moderator/moderator_earnings_screen.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      // Root & Splash
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return OtpVerificationScreen(
            phone: extra['phone'] as String? ?? '',
            purpose: extra['purpose'] as String? ?? 'login',
            name: extra['name'] as String?,
          );
        },
      ),

      // Main Navigation Routes (0: Home, 1: Match, 2: Wallet, 3: Profile)
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainNavScreen(initialIndex: 0),
      ),
      GoRoute(
        path: '/my-matches',
        builder: (context, state) => const MainNavScreen(initialIndex: 1),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const MainNavScreen(initialIndex: 1),
      ),
      GoRoute(
        path: '/wallet',
        builder: (context, state) => const MainNavScreen(initialIndex: 2),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const MainNavScreen(initialIndex: 3),
      ),

      // Select Mode (Categories Grid)
      GoRoute(
        path: '/select-mode',
        builder: (context, state) => const SelectModeScreen(),
      ),

      // Tournament Match List (Free Fire Matches)
      GoRoute(
        path: '/matches',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return MatchesScreen(
            categoryId: extra?['categoryId'] as int?,
            categoryName: extra?['categoryName'] as String?,
          );
        },
      ),

      // Tournament Match Detail (Join the Battle)
      GoRoute(
        path: '/matches/:id',
        builder: (context, state) {
          final idStr = state.pathParameters['id'] ?? '0';
          final id = int.tryParse(idStr) ?? 0;
          return MatchDetailScreen(tournamentId: id);
        },
      ),

      // Wallet actions
      GoRoute(
        path: '/wallet/deposit',
        builder: (context, state) => const DepositScreen(),
      ),
      GoRoute(
        path: '/wallet/withdraw',
        builder: (context, state) => const WithdrawScreen(),
      ),
      GoRoute(
        path: '/wallet/transactions',
        builder: (context, state) => const TransactionHistoryScreen(),
      ),

      // Notifications
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Profile sub-pages
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const SupportScreen(),
      ),

      // Moderator Hub & Features
      GoRoute(
        path: '/moderator',
        builder: (context, state) => const ModeratorHubScreen(),
      ),
      GoRoute(
        path: '/moderator/apply',
        builder: (context, state) => const ApplyModeratorScreen(),
      ),
      GoRoute(
        path: '/moderator/create-match',
        builder: (context, state) => const CreateMatchScreen(),
      ),
      GoRoute(
        path: '/moderator/update-room',
        builder: (context, state) {
          final idParam = state.uri.queryParameters['id'];
          final id = idParam != null ? int.tryParse(idParam) : null;
          return UpdateRoomScreen(initialTournamentId: id);
        },
      ),
      GoRoute(
        path: '/moderator/submit-results',
        builder: (context, state) {
          final idParam = state.uri.queryParameters['id'];
          final id = idParam != null ? int.tryParse(idParam) : null;
          return SubmitResultsScreen(tournamentId: id);
        },
      ),
      GoRoute(
        path: '/moderator/earnings',
        builder: (context, state) => const ModeratorEarningsScreen(),
      ),
    ],
  );
}
