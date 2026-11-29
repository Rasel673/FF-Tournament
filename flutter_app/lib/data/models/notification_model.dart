class NotificationModel {
  final int id;
  final String title;
  final String description;
  final String? largeImage;
  final String? smallIcon;
  final String? target;
  final Map<String, dynamic>? data;
  final DateTime? createdAt;
  final String createdAtLabel;

  bool get isRead => true;
  String get type => target ?? 'general';
  String get timeAgo => createdAtLabel;
  String get message => description;

  NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    this.largeImage,
    this.smallIcon,
    this.target,
    this.data,
    this.createdAt,
    required this.createdAtLabel,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    DateTime? dt;
    if (json['created_at'] != null) {
      dt = DateTime.tryParse(json['created_at'].toString());
    }

    return NotificationModel(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? 'Notification',
      description: json['description'] as String? ?? '',
      largeImage: json['large_image'] as String?,
      smallIcon: json['small_icon'] as String? ?? json['small_image'] as String?,
      target: json['target'] as String?,
      data: json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : null,
      createdAt: dt,
      createdAtLabel: json['created_at_label'] as String? ?? '',
    );
  }
}
