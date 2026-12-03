import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/theme/mission_theme.dart';
import '../../core/widgets/section_header.dart';

class MissionsScreen extends StatefulWidget {
  const MissionsScreen({super.key});
  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen> {
  List<Map<String, Object?>> _missions = [];
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await AppDatabase.instance.todayMissions();
    if (mounted)
      setState(() {
        _missions = rows;
        _loading = false;
      });
  }

  Future<void> _addMission() async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a mission'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 70,
          decoration: const InputDecoration(
            hintText: 'What do you want to complete?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (title != null && title.isNotEmpty) {
      await AppDatabase.instance.addMission(title, 'PERSONAL');
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = _missions
        .where((m) => (m['completed'] as int) == 1)
        .length;
    final progress = _missions.isEmpty ? 0.0 : completed / _missions.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily missions'),
        actions: [
          IconButton(
            onPressed: _addMission,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMission,
        backgroundColor: MissionColors.primary,
        foregroundColor: MissionColors.canvas,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add mission',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              color: MissionColors.primary,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 5, 20, 100),
                children: [
                  const Text(
                    'CONSISTENCY OVER INTENSITY',
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 1.6,
                      color: MissionColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Make today count.',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 17),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF24392A), Color(0xFF151F18)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFF40543F)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 68,
                          height: 68,
                          child: CustomPaint(
                            painter: _MissionRing(progress),
                            child: Center(
                              child: Text(
                                '${(progress * 100).round()}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: MissionColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$completed of ${_missions.length} completed',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'A clear plan makes consistency easier.',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: MissionColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const SectionHeader(title: 'YOUR CHECKLIST'),
                  const SizedBox(height: 10),
                  if (_missions.isEmpty)
                    const Text(
                      'Add your first mission to get started.',
                      style: TextStyle(color: MissionColors.muted),
                    )
                  else
                    ..._missions.map((m) {
                      final done = (m['completed'] as int) == 1;
                      final category = (m['category'] as String);
                      final icon = category == 'FITNESS'
                          ? Icons.directions_run_rounded
                          : category == 'STUDY'
                          ? Icons.menu_book_rounded
                          : category == 'REVISION'
                          ? Icons.replay_rounded
                          : Icons.check_circle_outline_rounded;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(bottom: 9),
                        decoration: BoxDecoration(
                          color: MissionColors.surface,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                            color: done
                                ? MissionColors.primary.withOpacity(.35)
                                : MissionColors.line,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(17),
                          clipBehavior: Clip.antiAlias,
                          child: CheckboxListTile(
                            value: done,
                            onChanged: (value) async {
                              await AppDatabase.instance.toggleMission(
                                m['id'] as String,
                                value ?? false,
                              );
                              await _load();
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: MissionColors.primary,
                            checkColor: MissionColors.canvas,
                            secondary: Icon(
                              icon,
                              color: done
                                  ? MissionColors.primary
                                  : MissionColors.dim,
                              size: 19,
                            ),
                            title: Text(
                              m['title'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: done
                                    ? MissionColors.muted
                                    : MissionColors.text,
                              ),
                            ),
                            subtitle: Text(
                              category,
                              style: const TextStyle(
                                fontSize: 8,
                                letterSpacing: 1.1,
                                color: MissionColors.dim,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 12),
                  const Text(
                    'Rest, recovery and college responsibilities are part of a good plan. Add only what fits your day.',
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.5,
                      color: MissionColors.dim,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _MissionRing extends CustomPainter {
  _MissionRing(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = size.width / 2 - 4;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withOpacity(.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708,
      6.2832 * progress,
      false,
      Paint()
        ..color = MissionColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MissionRing oldDelegate) =>
      oldDelegate.progress != progress;
}
