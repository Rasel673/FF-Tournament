class ApiEndpoints {
  // Auth
  static const String sendOtp = '/send-otp';
  static const String resendOtp = '/resend-otp';
  static const String register = '/register';
  static const String verifyOtp = '/verify-otp';
  static const String login = '/login';
  static const String logout = '/logout';

  // Home & Dashboard
  static const String home = '/home';

  // Banners & Notifications
  static const String banners = '/banners';
  static const String notifications = '/notifications';

  // Categories & Tournaments
  static const String categories = '/categories';
  static String categoryTournaments(int id) => '/categories/$id/tournaments';
  static const String tournaments = '/tournaments';
  static String tournamentDetail(int id) => '/tournaments/$id';
  static String joinTournament(int id) => '/tournaments/$id/join';

  // Wallet & Transactions
  static const String wallet = '/wallet';
  static const String deposit = '/wallet/deposit';
  static const String withdraw = '/wallet/withdraw';
  static const String transactions = '/transactions';

  // User & History
  static const String profile = '/profile';
  static const String playerHistory = '/player-history';
  static const String support = '/support';

  // Moderator Hub
  static const String moderatorApply = '/moderator/apply';
  static const String moderatorStatus = '/moderator/status';
  static const String moderatorTournaments = '/moderator/tournaments';
  static const String moderatorCreateTournament = '/moderator/tournaments';
  static String moderatorRoom(int id) => '/moderator/tournaments/$id/room';
  static String moderatorResults(int id) => '/moderator/tournaments/$id/results';
  static const String moderatorEarnings = '/moderator/earnings';
  static const String moderatorWithdraw = '/moderator/withdraw';
}
