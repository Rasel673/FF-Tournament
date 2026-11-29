class CategoryModel {
  final int id;
  final String title;
  final String? imageUrl;
  final String? shortDescription;
  final int tournamentsCount;
  final String matchesLabel;

  String get name => title;
  String? get iconUrl => imageUrl;

  CategoryModel({
    required this.id,
    required this.title,
    this.imageUrl,
    this.shortDescription,
    required this.tournamentsCount,
    required this.matchesLabel,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      shortDescription: json['short_description'] as String?,
      tournamentsCount: json['tournaments_count'] as int? ?? json['matches_count'] as int? ?? 0,
      matchesLabel: json['matches_label'] as String? ?? '${json['tournaments_count'] ?? 0} matches',
    );
  }
}
