// lib/data/models/live_like_model.dart

class LiveLikeModel {
  final String userId;        // ✅ Fixed: was "oderId"
  final String userName;
  final int count;
  final DateTime timestamp;

  LiveLikeModel({
    required this.userId,     // ✅ Now matches the field name
    required this.userName,
    this.count = 1,
    required this.timestamp,
  });

  factory LiveLikeModel.fromJson(Map<String, dynamic> json) {
    return LiveLikeModel(
      userId: json['user_id'] ?? '',
      userName: json['user_name'] ?? 'Anonymous',
      count: json['count'] ?? 1,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'user_name': userName,
    'count': count,
    'timestamp': timestamp.toIso8601String(),
  };

  LiveLikeModel copyWith({
    String? userId,
    String? userName,
    int? count,
    DateTime? timestamp,
  }) {
    return LiveLikeModel(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      count: count ?? this.count,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'LiveLikeModel(userId: $userId, userName: $userName, count: $count)';
  }
}