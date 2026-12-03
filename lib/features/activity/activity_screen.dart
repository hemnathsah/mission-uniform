import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/models/activity_session.dart';
import '../../core/services/activity_tracker.dart';
import '../../core/theme/mission_theme.dart';
import '../../core/widgets/section_header.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});
  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final ActivityTracker _tracker = ActivityTracker();
  String _type = 'run';
  bool _busy = false;
  String? _error;
  List<ActivitySession> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final rows = await AppDatabase.instance.recentActivities();
    if (mounted) setState(() => _history = rows);
  }

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _tracker.start(_type, () {
        if (mounted) setState(() {});
      });
    } catch (e) {
      if (mounted)
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _finish() async {
    setState(() => _busy = true);
    await _tracker.finish();
    await _loadHistory();
    if (mounted)
      setState(() {
        _busy = false;
        _error = null;
      });
  }

  String _time(int seconds) =>
      '${(seconds ~/ 3600).toString().padLeft(2, '0')}:${((seconds % 3600) ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  String _pace(double meters, int seconds) {
    if (meters < 50) return '--:--';
    final value = (seconds / (meters / 1000)).round();
    return '${value ~/ 60}:${(value % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final active = _tracker.isTracking;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            onPressed: _loadHistory,
            icon: const Icon(Icons.refresh_rounded, color: MissionColors.muted),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: MissionColors.primary,
        onRefresh: _loadHistory,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          children: [
            const Text(
              'MOVE WITH INTENT',
              style: TextStyle(
                color: MissionColors.primary,
                fontSize: 10,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your next kilometre starts here.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: MissionColors.surface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: MissionColors.line),
              ),
              child: Row(
                children: [
                  _typeChip('run', Icons.directions_run_rounded, 'Run'),
                  _typeChip('walk', Icons.directions_walk_rounded, 'Walk'),
                  _typeChip('cycle', Icons.directions_bike_rounded, 'Cycle'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(21),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF24382A), Color(0xFF151F18)],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFF3A503C)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        'LIVE SESSION',
                        style: TextStyle(
                          fontSize: 9,
                          color: Color(0xFFB0C2AD),
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? MissionColors.primary.withOpacity(.16)
                              : Colors.white.withOpacity(.07),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: active
                                  ? MissionColors.primary
                                  : MissionColors.dim,
                              size: 6,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              active
                                  ? (_tracker.isPaused ? 'PAUSED' : 'RECORDING')
                                  : 'READY',
                              style: const TextStyle(
                                fontSize: 8,
                                color: MissionColors.text,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 27),
                  Text(
                    (_tracker.distanceMeters / 1000).toStringAsFixed(2),
                    style: const TextStyle(
                      fontSize: 54,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -2.8,
                      height: 1,
                      color: MissionColors.text,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'KILOMETRES',
                    style: TextStyle(
                      color: Color(0xFF9FB29F),
                      letterSpacing: 2.2,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _liveStat(
                          'DURATION',
                          _time(_tracker.elapsedSeconds),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 38,
                        color: Colors.white.withOpacity(.13),
                      ),
                      Expanded(
                        child: _liveStat(
                          _type == 'cycle' ? 'AVG SPEED' : 'AVG PACE',
                          _type == 'cycle'
                              ? '${_tracker.elapsedSeconds == 0 ? '0.0' : (_tracker.distanceMeters / _tracker.elapsedSeconds * 3.6).toStringAsFixed(1)} km/h'
                              : '${_pace(_tracker.distanceMeters, _tracker.elapsedSeconds)} /km',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 23),
                  if (!active)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _start,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(_busy ? 'Starting GPS…' : 'Start tracking'),
                        style: FilledButton.styleFrom(
                          backgroundColor: MissionColors.primary,
                          foregroundColor: MissionColors.canvas,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (active)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _busy
                                ? null
                                : () {
                                    setState(() {
                                      if (_tracker.isPaused) {
                                        _tracker.resume(() {
                                          if (mounted) setState(() {});
                                        });
                                      } else {
                                        _tracker.pause();
                                      }
                                    });
                                  },
                            icon: Icon(
                              _tracker.isPaused
                                  ? Icons.play_arrow_rounded
                                  : Icons.pause_rounded,
                            ),
                            label: Text(_tracker.isPaused ? 'Resume' : 'Pause'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: MissionColors.text,
                              side: const BorderSide(color: Color(0xFF536653)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _finish,
                            icon: const Icon(Icons.stop_rounded),
                            label: const Text('Finish'),
                            style: FilledButton.styleFrom(
                              backgroundColor: MissionColors.primary,
                              foregroundColor: MissionColors.canvas,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 13),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: MissionColors.red,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  const Text(
                    'Keep this screen open during the initial GPS tracker release. Background tracking is a separate milestone.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF9FB29F),
                      fontSize: 9,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const SectionHeader(title: 'RECENT ACTIVITIES'),
            const SizedBox(height: 10),
            if (_history.isEmpty)
              _emptyHistory()
            else
              ..._history.map(_historyTile),
          ],
        ),
      ),
    );
  }

  Widget _typeChip(String type, IconData icon, String label) {
    final selected = _type == type;
    return Expanded(
      child: GestureDetector(
        onTap: _tracker.isTracking ? null : () => setState(() => _type = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? MissionColors.surfaceSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? MissionColors.primary : MissionColors.dim,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? MissionColors.text : MissionColors.dim,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _liveStat(String label, String value) => Column(
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 8,
          letterSpacing: 1.2,
          color: Color(0xFF9FB29F),
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        value,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: MissionColors.text,
        ),
      ),
    ],
  );
  Widget _emptyHistory() => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: MissionColors.surface,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: MissionColors.line),
    ),
    child: const Column(
      children: [
        Icon(Icons.route_rounded, color: MissionColors.dim, size: 25),
        SizedBox(height: 8),
        Text(
          'Your activity history will appear here.',
          style: TextStyle(color: MissionColors.muted, fontSize: 12),
        ),
        SizedBox(height: 3),
        Text(
          'Your sessions are saved locally on this phone.',
          style: TextStyle(color: MissionColors.dim, fontSize: 10),
        ),
      ],
    ),
  );
  Widget _historyTile(ActivitySession s) {
    final icon = s.type == 'cycle'
        ? Icons.directions_bike_rounded
        : s.type == 'walk'
        ? Icons.directions_walk_rounded
        : Icons.directions_run_rounded;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MissionColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: MissionColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: MissionColors.primary.withOpacity(.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: MissionColors.primary),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.type.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${s.startedAt.day.toString().padLeft(2, '0')}/${s.startedAt.month.toString().padLeft(2, '0')}/${s.startedAt.year} · ${s.durationLabel}',
                  style: const TextStyle(
                    color: MissionColors.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            s.distanceLabel,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
