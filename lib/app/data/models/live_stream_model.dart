// lib/app/data/models/live_stream_model.dart

class LiveStreamModel {
  final String id;
  final String title;
  final String hostId;
  final String hostName;
  final String? hostAvatar;
  final String type; // 'video' or 'audio'
  final String status; // 'live' or 'ended'
  final int viewerCount;
  final int likeCount;
  final String? thumbnailUrl;
  final String? country;
  final String? countryCode;
  final DateTime? startedAt;
  final Map<String, dynamic>? hostData;

  LiveStreamModel({
    required this.id,
    required this.title,
    required this.hostId,
    required this.hostName,
    this.hostAvatar,
    this.type = 'video',
    this.status = 'live',
    this.viewerCount = 0,
    this.likeCount = 0,
    this.thumbnailUrl,
    this.country,
    this.countryCode,
    this.startedAt,
    this.hostData,
  });

  factory LiveStreamModel.fromJson(Map<String, dynamic> json) {
    // Handle nested host data
    final host = json['host'] ?? json['user'] ?? {};

    return LiveStreamModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? 'Live Stream',
      hostId: json['hostId'] ?? host['_id'] ?? host['id'] ?? '',
      hostName: json['hostName'] ?? host['name'] ?? 'Unknown',
      hostAvatar: json['hostAvatar'] ?? host['avatar'],
      type: json['type'] ?? 'video',
      status: json['status'] ?? 'live',
      viewerCount: json['viewerCount'] ?? json['viewers'] ?? 0,
      likeCount: json['likeCount'] ?? json['likes'] ?? 0,
      thumbnailUrl: json['thumbnailUrl'] ?? json['thumbnail'],
      country: json['country'] ?? host['country'],
      countryCode: json['countryCode'] ?? host['countryCode'],
      startedAt: json['startedAt'] != null
          ? DateTime.tryParse(json['startedAt'])
          : json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      hostData: host is Map<String, dynamic> ? host : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'hostId': hostId,
    'hostName': hostName,
    'hostAvatar': hostAvatar,
    'type': type,
    'status': status,
    'viewerCount': viewerCount,
    'likeCount': likeCount,
    'thumbnailUrl': thumbnailUrl,
    'country': country,
    'countryCode': countryCode,
    'startedAt': startedAt?.toIso8601String(),
  };

  String get formattedViewers {
    if (viewerCount >= 1000000) {
      return '${(viewerCount / 1000000).toStringAsFixed(1)}M';
    } else if (viewerCount >= 1000) {
      return '${(viewerCount / 1000).toStringAsFixed(1)}K';
    }
    return viewerCount.toString();
  }

  String get liveDuration {
    if (startedAt == null) return '';
    final diff = DateTime.now().difference(startedAt!);
    if (diff.inHours > 0) {
      return '${diff.inHours}h ${diff.inMinutes.remainder(60)}m';
    }
    return '${diff.inMinutes}m';
  }

  bool get isVideoLive => type == 'video';
  bool get isAudioLive => type == 'audio';
  bool get isActive => status == 'live';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is LiveStreamModel &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;
}