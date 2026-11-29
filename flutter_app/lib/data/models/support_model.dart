class SupportModel {
  final String? title;
  final String? subtitle;
  final String? buttonText;
  final String? phone;
  final String? whatsapp;
  final String? telegram;
  final String? email;
  final String? rulesTitle;
  final List<String> defaultRules;
  final int minTournamentsForModerator;

  SupportModel({
    this.title,
    this.subtitle,
    this.buttonText,
    this.phone,
    this.whatsapp,
    this.telegram,
    this.email,
    this.rulesTitle,
    this.defaultRules = const [],
    this.minTournamentsForModerator = 5,
  });

  factory SupportModel.fromJson(Map<String, dynamic> json) {
    String? nonEmpty(dynamic v) {
      final s = v?.toString().trim();
      return (s != null && s.isNotEmpty) ? s : null;
    }

    final rawRules = json['default_rules'];
    final rules = <String>[];
    if (rawRules is List) {
      for (final item in rawRules) {
        final line = item?.toString().trim();
        if (line != null && line.isNotEmpty) rules.add(line);
      }
    }

    final rawMin = json['min_tournaments_for_moderator'];
    final minMod = rawMin is num ? rawMin.toInt() : (int.tryParse('${rawMin ?? 5}') ?? 5);

    return SupportModel(
      title: nonEmpty(json['title']),
      subtitle: nonEmpty(json['subtitle']),
      buttonText: nonEmpty(json['button_text']),
      phone: nonEmpty(json['phone']),
      whatsapp: nonEmpty(json['whatsapp']),
      telegram: nonEmpty(json['telegram']),
      email: nonEmpty(json['email']),
      rulesTitle: nonEmpty(json['rules_title']),
      defaultRules: rules,
      minTournamentsForModerator: minMod,
    );
  }
}
