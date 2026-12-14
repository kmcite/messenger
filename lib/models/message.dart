class Message {
  Message();

  int id = 0;
  String message = '';
  int? senderId;
  int? recipientId;
  DateTime? time;
  bool isGlobal = false;
  bool read = false;
  List<int> readByUserIds = const [];
  String? storageId;

  bool isUnreadFor(int userId) {
    if (senderId == userId) return false;
    if (isGlobal) return !readByUserIds.contains(userId);
    if (recipientId != userId) return false;
    return !read;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'message': message,
        'isGlobal': isGlobal,
        'read': read,
        'readByUserIds': readByUserIds,
        if (senderId != null) 'senderId': senderId,
        if (recipientId != null) 'recipientId': recipientId,
        if (time != null) 'time': time!.toIso8601String(),
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message()
    ..id = json['id'] as int? ?? 0
    ..message = json['message'] as String? ?? ''
    ..senderId = json['senderId'] as int?
    ..recipientId = json['recipientId'] as int?
    ..isGlobal = json['isGlobal'] as bool? ?? false
    ..read = json['read'] as bool? ?? false
    ..readByUserIds = (json['readByUserIds'] as List<dynamic>?)
            ?.map((e) => e as int)
            .toList() ??
        const []
    ..time = json['time'] != null
        ? DateTime.tryParse(json['time'] as String)
        : null;
}