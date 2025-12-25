// lib/data/models/live_comment_model.dart

enum CommentType {
  text,
  join,
  leave,
  system,
  gift, // Add this
}

class LiveCommentModel {
  final String id;
  final String userId;
  final String userName;
  final String message;
  final DateTime timestamp;
  final CommentType type;
  final bool isHost;
  final String? avatarUrl;

  LiveCommentModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.message,
    required this.timestamp,
    this.type = CommentType.text,
    this.isHost = false,
    this.avatarUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'userName': userName,
    'message': message,
    'timestamp': timestamp.toIso8601String(),
    'type': type.name,
    'isHost': isHost,
    'avatarUrl': avatarUrl,
  };

  factory LiveCommentModel.fromJson(Map<String, dynamic> json) {
    return LiveCommentModel(
      id: json['id'] ?? json['_id'] ?? '',
      userId: json['userId'] ?? json['user']?['_id'] ?? '',
      userName: json['userName'] ?? json['user']?['name'] ?? 'User',
      message: json['message'] ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] ?? json['createdAt'] ?? '') ?? DateTime.now(),
      type: CommentType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => CommentType.text,
      ),
      isHost: json['isHost'] ?? false,
      avatarUrl: json['avatarUrl'] ?? json['user']?['avatar'],
    );
  }
}