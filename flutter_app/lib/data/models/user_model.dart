class UserModel {
  final int id;
  final String name;
  final String? uid;
  final String phone;
  final String? avatar;
  final int balance;
  final String balanceFormatted;
  final bool isAdmin;
  final bool isModerator;
  final int moderatorBalance;
  final int tournamentsPlayed;
  final bool canApplyModerator;
  final bool hasUnreadNotifications;
  final int notificationsCount;

  String? get gameUid => uid;

  UserModel({
    required this.id,
    required this.name,
    this.uid,
    required this.phone,
    this.avatar,
    required this.balance,
    required this.balanceFormatted,
    this.isAdmin = false,
    required this.isModerator,
    required this.moderatorBalance,
    required this.tournamentsPlayed,
    required this.canApplyModerator,
    required this.hasUnreadNotifications,
    required this.notificationsCount,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v, [int fallback = 0]) =>
        v is num ? v.toInt() : (int.tryParse('${v ?? ''}') ?? fallback);

    return UserModel(
      id: toInt(json['id']),
      name: json['name']?.toString() ?? 'Player',
      uid: json['uid']?.toString(),
      phone: json['phone']?.toString() ?? '',
      avatar: json['avatar']?.toString(),
      balance: toInt(json['balance']),
      balanceFormatted: json['balance_formatted']?.toString() ?? '${toInt(json['balance'])} BDT',
      isAdmin: json['is_admin'] == true || json['is_admin'] == 1,
      isModerator: json['is_moderator'] == true || json['is_moderator'] == 1,
      moderatorBalance: toInt(json['moderator_balance']),
      tournamentsPlayed: toInt(json['tournaments_played']),
      canApplyModerator: json['can_apply_moderator'] == true || json['can_apply_moderator'] == 1,
      hasUnreadNotifications: json['has_unread_notifications'] == true || json['has_unread_notifications'] == 1,
      notificationsCount: toInt(json['notifications_count']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'uid': uid,
      'phone': phone,
      'avatar': avatar,
      'balance': balance,
      'balance_formatted': balanceFormatted,
      'is_admin': isAdmin,
      'is_moderator': isModerator,
      'moderator_balance': moderatorBalance,
      'tournaments_played': tournamentsPlayed,
      'can_apply_moderator': canApplyModerator,
      'has_unread_notifications': hasUnreadNotifications,
      'notifications_count': notificationsCount,
    };
  }

  UserModel copyWith({
    String? name,
    String? uid,
    String? phone,
    String? avatar,
    int? balance,
    bool? isAdmin,
    bool? isModerator,
    int? moderatorBalance,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      uid: uid ?? this.uid,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      balance: balance ?? this.balance,
      balanceFormatted: balance != null ? '$balance BDT' : balanceFormatted,
      isAdmin: isAdmin ?? this.isAdmin,
      isModerator: isModerator ?? this.isModerator,
      moderatorBalance: moderatorBalance ?? this.moderatorBalance,
      tournamentsPlayed: tournamentsPlayed,
      canApplyModerator: canApplyModerator,
      hasUnreadNotifications: hasUnreadNotifications,
      notificationsCount: notificationsCount,
    );
  }
}
