import 'dart:async';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import '../database/app_database.dart';

class ActivityTracker {
  StreamSubscription<Position>? _subscription;
  final List<Position> _points = [];
  double distanceMeters = 0;
  DateTime? startedAt;
  int elapsedSeconds = 0;
  bool isPaused = false;
  bool isTracking = false;
  String type = 'run';
  Timer? _timer;

  Future<void> start(String activityType, void Function() onChanged) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception(
        'Turn on Location services before starting GPS tracking.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied)
      permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied)
      throw Exception('Location permission was denied.');
    if (permission == LocationPermission.deniedForever)
      throw Exception(
        'Location permission is permanently denied. Enable it in Android Settings.',
      );

    type = activityType;
    _points.clear();
    distanceMeters = 0;
    elapsedSeconds = 0;
    startedAt = DateTime.now();
    isTracking = true;
    isPaused = false;

    try {
      final first = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 20));
      _points.add(first);
    } catch (_) {
      // A first GPS fix may take time; continue listening for the first point.
    }
    _startPositionStream(onChanged);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isTracking && !isPaused) {
        elapsedSeconds++;
        onChanged();
      }
    });
    onChanged();
  }

  void _startPositionStream(void Function() onChanged) {
    _subscription?.cancel();
    _subscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 4,
          ),
        ).listen((position) {
          if (!isTracking || isPaused) return;
          if (_points.isNotEmpty) {
            final previous = _points.last;
            final delta = Geolocator.distanceBetween(
              previous.latitude,
              previous.longitude,
              position.latitude,
              position.longitude,
            );
            final plausible =
                position.accuracy <= 35 && delta > 0.7 && delta < 80;
            if (plausible) distanceMeters += delta;
          }
          _points.add(position);
          onChanged();
        });
  }

  void pause() {
    isPaused = true;
    _subscription?.pause();
  }

  void resume(void Function() onChanged) {
    isPaused = false;
    _startPositionStream(onChanged);
  }

  Future<void> finish() async {
    if (!isTracking || startedAt == null) return;
    isTracking = false;
    _timer?.cancel();
    await _subscription?.cancel();
    final ended = DateTime.now();
    final distanceKm = distanceMeters / 1000;
    final pace = distanceKm > 0 ? elapsedSeconds / distanceKm : null;
    final speed = elapsedSeconds > 0
        ? distanceMeters / elapsedSeconds * 3.6
        : null;
    final route = jsonEncode(
      _points
          .map(
            (p) => {
              'lat': p.latitude,
              'lng': p.longitude,
              'at': p.timestamp.millisecondsSinceEpoch,
              'accuracy': p.accuracy,
            },
          )
          .toList(),
    );
    await AppDatabase.instance.saveActivity(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      startedAt: startedAt!,
      endedAt: ended,
      durationSeconds: elapsedSeconds,
      distanceMeters: distanceMeters,
      averagePaceSecondsPerKm: type == 'cycle' ? null : pace,
      averageSpeedKmh: speed,
      routeJson: route,
    );
    _points.clear();
    startedAt = null;
  }

  Future<void> dispose() async {
    _timer?.cancel();
    await _subscription?.cancel();
  }
}
