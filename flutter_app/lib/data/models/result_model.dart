class ResultModel {
  final int? position;
  final int kills;
  final int prize;
  final String? playerName;
  final String? playerUid;

  int get totalPrize => prize;

  ResultModel({
    this.position,
    required this.kills,
    required this.prize,
    this.playerName,
    this.playerUid,
  });

  factory ResultModel.fromJson(Map<String, dynamic> json) {
    final player = json['player'];
    String? pName;
    String? pUid;
    if (player is Map<String, dynamic>) {
      pName = player['name'] as String?;
      pUid = player['uid'] as String?;
    }

    final rawPos = json['position'];
    final rawKills = json['kills'];
    final rawPrize = json['prize'];

    return ResultModel(
      position: rawPos is num ? rawPos.toInt() : int.tryParse('${rawPos ?? ''}'),
      kills: rawKills is num ? rawKills.toInt() : (int.tryParse('${rawKills ?? 0}') ?? 0),
      prize: rawPrize is num ? rawPrize.toInt() : (int.tryParse('${rawPrize ?? 0}') ?? 0),
      playerName: pName,
      playerUid: pUid,
    );
  }
}
