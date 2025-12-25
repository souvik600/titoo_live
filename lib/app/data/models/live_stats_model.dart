// lib/data/models/live_stats_model.dart
class LiveStatsModel {
  final int totalViews;
  final int peakViewers;
  final int totalLikes;
  final int totalComments;
  final int totalGifts;
  final Duration duration;
  final double earnings;

  LiveStatsModel({
    this.totalViews = 0,
    this.peakViewers = 0,
    this.totalLikes = 0,
    this.totalComments = 0,
    this.totalGifts = 0,
    this.duration = Duration.zero,
    this.earnings = 0.0,
  });

  LiveStatsModel copyWith({
    int? totalViews,
    int? peakViewers,
    int? totalLikes,
    int? totalComments,
    int? totalGifts,
    Duration? duration,
    double? earnings,
  }) {
    return LiveStatsModel(
      totalViews: totalViews ?? this.totalViews,
      peakViewers: peakViewers ?? this.peakViewers,
      totalLikes: totalLikes ?? this.totalLikes,
      totalComments: totalComments ?? this.totalComments,
      totalGifts: totalGifts ?? this.totalGifts,
      duration: duration ?? this.duration,
      earnings: earnings ?? this.earnings,
    );
  }
}