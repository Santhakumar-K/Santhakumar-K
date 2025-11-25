class NotificationMessage {
  const NotificationMessage({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic> payload;

  factory NotificationMessage.fromJson(Map<String, dynamic> json) {
    final payload = json['data'];

    return NotificationMessage(
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
      type: json['type'] as String,
      isRead: (json['is_read'] as bool?) ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      payload: payload is Map<String, dynamic>
          ? Map<String, dynamic>.from(payload)
          : const <String, dynamic>{},
    );
  }
}
