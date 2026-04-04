class NotificationModel {
  final String id;
  final String type;
  final String title;
  final String? message;
  final String actorName;
  final String? actorAvatarUrl;
  final String actorId;
  final String referenceType;
  final String referenceId;
  final bool isRead;
  final DateTime createdAt;
  final String timeAgo;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    this.message,
    required this.actorName,
    this.actorAvatarUrl,
    required this.actorId,
    required this.referenceType,
    required this.referenceId,
    required this.isRead,
    required this.createdAt,
    required this.timeAgo,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString(),
      actorName: json['actorName']?.toString() ?? '',
      actorAvatarUrl: json['actorAvatarUrl']?.toString(),
      actorId: json['actorId']?.toString() ?? '',
      referenceType: json['referenceType']?.toString() ?? '',
      referenceId: json['referenceId']?.toString() ?? '',
      isRead: json['isRead'] == true,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      timeAgo: json['timeAgo']?.toString() ?? '',
    );
  }
}








