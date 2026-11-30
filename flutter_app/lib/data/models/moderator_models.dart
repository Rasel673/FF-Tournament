import 'transaction_model.dart';

class ModeratorStatusModel {
  final bool isModerator;
  final int tournamentsPlayed;
  final int minTournamentsRequired;
  final bool canApply;
  final ModeratorApplicationModel? latestApplication;

  ModeratorStatusModel({
    required this.isModerator,
    required this.tournamentsPlayed,
    required this.minTournamentsRequired,
    required this.canApply,
    this.latestApplication,
  });

  factory ModeratorStatusModel.fromJson(Map<String, dynamic> json) {
    return ModeratorStatusModel(
      isModerator: json['is_moderator'] as bool? ?? false,
      tournamentsPlayed: json['tournaments_played'] as int? ?? 0,
      minTournamentsRequired: json['min_tournaments_required'] as int? ?? 5,
      canApply: json['can_apply'] as bool? ?? false,
      latestApplication: json['latest_application'] is Map<String, dynamic>
          ? ModeratorApplicationModel.fromJson(json['latest_application'])
          : null,
    );
  }
}

class ModeratorApplicationModel {
  final int id;
  final String status;
  final String? note;
  final String? adminNote;
  final String? createdAt;

  ModeratorApplicationModel({
    required this.id,
    required this.status,
    this.note,
    this.adminNote,
    this.createdAt,
  });

  factory ModeratorApplicationModel.fromJson(Map<String, dynamic> json) {
    return ModeratorApplicationModel(
      id: json['id'] as int? ?? 0,
      status: json['status'] as String? ?? 'pending',
      note: json['note'] as String?,
      adminNote: json['admin_note'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}

class ModeratorEarningsModel {
  final int moderatorBalance;
  final int walletBalance;
  final int withdrawableBalance;
  final int minWithdraw;
  final int pendingPayout;
  final int totalCommissionEarned;
  final int completedTournamentsCount;
  final List<TransactionModel> recentCommissions;

  int get availableBalance => withdrawableBalance;
  int get totalEarned => totalCommissionEarned;
  List<TransactionModel> get history => recentCommissions;

  ModeratorEarningsModel({
    required this.moderatorBalance,
    required this.walletBalance,
    required this.withdrawableBalance,
    required this.minWithdraw,
    required this.pendingPayout,
    required this.totalCommissionEarned,
    required this.completedTournamentsCount,
    required this.recentCommissions,
  });

  factory ModeratorEarningsModel.fromJson(Map<String, dynamic> json) {
    final list = <TransactionModel>[];
    if (json['recent_commissions'] is List) {
      for (final item in json['recent_commissions']) {
        if (item is Map<String, dynamic>) {
          list.add(TransactionModel.fromJson(item));
        }
      }
    }

    final modBal = (json['moderator_balance'] as num?)?.toInt() ?? 0;
    final wallBal = (json['wallet_balance'] as num?)?.toInt() ?? modBal;
    final rawWithdrawable = (json['withdrawable_balance'] as num?)?.toInt();
    final withdrawBal = rawWithdrawable ?? (modBal < wallBal ? modBal : wallBal);

    return ModeratorEarningsModel(
      moderatorBalance: modBal,
      walletBalance: wallBal,
      withdrawableBalance: withdrawBal < 0 ? 0 : withdrawBal,
      minWithdraw: (json['min_withdraw'] as num?)?.toInt() ?? 50,
      pendingPayout: (json['pending_payout'] as num?)?.toInt() ?? 0,
      totalCommissionEarned: (json['total_commission_earned'] as num?)?.toInt() ?? 0,
      completedTournamentsCount: (json['completed_tournaments_count'] as num?)?.toInt() ?? 0,
      recentCommissions: list,
    );
  }
}
