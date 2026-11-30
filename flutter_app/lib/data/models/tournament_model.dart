import 'package:intl/intl.dart';
import 'result_model.dart';

class PrizeDistributionItem {
  final String position;
  final int prize;
  final String prizeFormatted;

  PrizeDistributionItem({
    required this.position,
    required this.prize,
    required this.prizeFormatted,
  });

  factory PrizeDistributionItem.fromJson(Map<String, dynamic> json) {
    return PrizeDistributionItem(
      position: json['position'] as String? ?? '',
      prize: (json['prize'] as num?)?.toInt() ?? 0,
      prizeFormatted: json['prize_formatted'] as String? ?? '${json['prize'] ?? 0} Taka',
    );
  }
}

class JoinedPlayerItem {
  final int userId;
  final String name;
  final String? uid;

  JoinedPlayerItem({
    required this.userId,
    required this.name,
    this.uid,
  });

  factory JoinedPlayerItem.fromJson(Map<String, dynamic> json) {
    return JoinedPlayerItem(
      userId: (json['user_id'] as num?)?.toInt() ?? (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Player',
      uid: json['uid']?.toString(),
    );
  }
}

class TournamentModel {
  final int id;
  final String matchNumber;
  final String title;
  final String? imageUrl;
  final String? bannerImageUrl;
  final String? tutorialImageUrl;
  final String? categoryImageUrl;
  final int? categoryId;
  final String? categoryTitle;
  final String map;
  final String type;
  final int entryFee;
  final int prize;
  final int perKill;
  final int slots;
  final int slotsFilled;
  final int playersNeeded;
  final int progressPercentage;
  final String status;
  final DateTime? startTime;
  final String? startTimeFormatted;
  final int startsInSeconds;
  final String startsInFormatted;
  final List<PrizeDistributionItem> prizePoolDistribution;
  final String rulesTitle;
  final List<String> rules;
  final String? tutorialVideoUrl;
  final bool isJoined;
  final bool canJoin;
  final String? roomId;
  final String? roomPassword;
  final String? resultNote;
  final String? proofImage;
  final List<ResultModel> results;
  final List<JoinedPlayerItem> joinedPlayers;
  final int? playerPosition;
  final int? playerKills;
  final double? playerPrize;

  String get tournamentTitle => title;
  int? get position => playerPosition;
  int get kills => playerKills ?? 0;
  double get prizeWon => playerPrize ?? 0.0;
  bool get isCompleted => status == 'completed';
  int get totalSlots => slots;
  int get joinedSlots => slotsFilled;
  int get perKillRate => perKill;
  String? get localStartTimeLabel => startTime != null
      ? DateFormat('dd MMM yyyy, hh:mm a').format(startTime!.toLocal())
      : startTimeFormatted;

  TournamentModel({
    required this.id,
    required this.matchNumber,
    required this.title,
    this.imageUrl,
    this.bannerImageUrl,
    this.tutorialImageUrl,
    this.categoryImageUrl,
    this.categoryId,
    this.categoryTitle,
    required this.map,
    required this.type,
    required this.entryFee,
    required this.prize,
    required this.perKill,
    required this.slots,
    required this.slotsFilled,
    required this.playersNeeded,
    required this.progressPercentage,
    required this.status,
    this.startTime,
    this.startTimeFormatted,
    required this.startsInSeconds,
    required this.startsInFormatted,
    required this.prizePoolDistribution,
    required this.rulesTitle,
    required this.rules,
    this.tutorialVideoUrl,
    required this.isJoined,
    required this.canJoin,
    this.roomId,
    this.roomPassword,
    this.resultNote,
    this.proofImage,
    required this.results,
    this.joinedPlayers = const [],
    this.playerPosition,
    this.playerKills,
    this.playerPrize,
  });

  factory TournamentModel.fromJson(Map<String, dynamic> json) {
    final cat = json['category'];
    String? cTitle;
    String? cImg;
    if (cat is Map<String, dynamic>) {
      cTitle = cat['title'] as String?;
      cImg = cat['image_url'] as String?;
    }

    final startsInMap = json['starts_in'];
    int totalSec = 0;
    String formattedTime = '';
    if (startsInMap is Map<String, dynamic>) {
      totalSec = startsInMap['total_seconds'] as int? ?? 0;
      formattedTime = startsInMap['formatted'] as String? ?? '';
    }

    final prizeListRaw = json['prize_pool_distribution'];
    final List<PrizeDistributionItem> prizePool = [];
    if (prizeListRaw is List) {
      for (final item in prizeListRaw) {
        if (item is Map<String, dynamic>) {
          prizePool.add(PrizeDistributionItem.fromJson(item));
        }
      }
    }

    final rulesRaw = json['rules'];
    final List<String> rulesList = [];
    if (rulesRaw is List) {
      for (final r in rulesRaw) {
        rulesList.add(r.toString());
      }
    }

    final resultsRaw = json['results'];
    final List<ResultModel> resultsList = [];
    if (resultsRaw is List) {
      for (final res in resultsRaw) {
        if (res is Map<String, dynamic>) {
          resultsList.add(ResultModel.fromJson(res));
        }
      }
    }

    final joinedRaw = json['joined_players'];
    final List<JoinedPlayerItem> joinedList = [];
    if (joinedRaw is List) {
      for (final item in joinedRaw) {
        if (item is Map<String, dynamic>) {
          joinedList.add(JoinedPlayerItem.fromJson(item));
        }
      }
    }

    DateTime? parsedStart;
    if (json['start_time'] != null) {
      parsedStart = DateTime.tryParse(json['start_time'].toString());
    }

    return TournamentModel(
      id: (json['tournament_id'] as int?) ?? (json['id'] as int?) ?? 0,
      matchNumber: json['match_number'] as String? ?? 'No.${json['id'] ?? 0}',
      title: json['title'] as String? ?? 'Tournament',
      imageUrl: json['image_url'] as String?,
      bannerImageUrl: json['banner_image_url'] as String?,
      tutorialImageUrl: json['tutorial_image_url'] as String?,
      categoryImageUrl: cImg,
      categoryId: json['category_id'] as int?,
      categoryTitle: cTitle,
      map: json['map'] as String? ?? 'Bermuda',
      type: json['type'] as String? ?? 'Solo',
      entryFee: json['entry_fee'] as int? ?? 0,
      prize: json['prize'] as int? ?? json['winning_prize'] as int? ?? 0,
      perKill: json['per_kill'] as int? ?? 0,
      slots: json['slots'] as int? ?? 48,
      slotsFilled: json['slots_filled'] as int? ?? 0,
      playersNeeded: json['players_needed'] as int? ?? 0,
      progressPercentage: json['progress_percentage'] as int? ?? 0,
      status: json['status'] as String? ?? 'upcoming',
      startTime: parsedStart,
      startTimeFormatted: json['start_time_formatted'] as String?,
      startsInSeconds: totalSec,
      startsInFormatted: formattedTime,
      prizePoolDistribution: prizePool,
      rulesTitle: json['rules_title'] as String? ?? 'Match Rules',
      rules: rulesList,
      tutorialVideoUrl: json['tutorial_video_url'] as String?,
      isJoined: json['is_joined'] as bool? ?? false,
      canJoin: json['can_join'] as bool? ?? false,
      roomId: json['room_id'] as String?,
      roomPassword: json['room_password'] as String?,
      resultNote: json['result_note'] as String?,
      proofImage: json['proof_image'] as String?,
      results: resultsList,
      joinedPlayers: joinedList,
      playerPosition: json['player_position'] as int? ?? json['position'] as int?,
      playerKills: json['player_kills'] as int? ?? json['kills'] as int?,
      playerPrize: (json['player_prize'] as num?)?.toDouble() ?? (json['won_prize'] as num?)?.toDouble(),
    );
  }
}
