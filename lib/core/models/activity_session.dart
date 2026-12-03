class ActivitySession {
  const ActivitySession({
    required this.id,
    required this.type,
    required this.startedAt,
    required this.endedAt,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.averagePaceSecondsPerKm,
    required this.averageSpeedKmh,
    required this.routeJson,
  });

  final String id;
  final String type;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;
  final double distanceMeters;
  final double? averagePaceSecondsPerKm;
  final double? averageSpeedKmh;
  final String routeJson;

  factory ActivitySession.fromMap(Map<String, Object?> map) {
    final pace = map['average_pace_seconds_per_km'];
    final speed = map['average_speed_kmh'];
    return ActivitySession(
      id: map['id'] as String,
      type: map['activity_type'] as String,
      startedAt: DateTime.fromMillisecondsSinceEpoch(map['started_at'] as int),
      endedAt: DateTime.fromMillisecondsSinceEpoch(map['ended_at'] as int),
      durationSeconds: map['duration_seconds'] as int,
      distanceMeters: (map['distance_meters'] as num).toDouble(),
      averagePaceSecondsPerKm: pace == null ? null : (pace as num).toDouble(),
      averageSpeedKmh: speed == null ? null : (speed as num).toDouble(),
      routeJson: map['route_json'] as String? ?? '[]',
    );
  }

  String get distanceLabel =>
      '${(distanceMeters / 1000).toStringAsFixed(2)} km';

  String get durationLabel {
    final hours = durationSeconds ~/ 3600;
    final minutes = (durationSeconds % 3600) ~/ 60;
    final seconds = durationSeconds % 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m ${seconds}s';
    return '${seconds}s';
  }
}
