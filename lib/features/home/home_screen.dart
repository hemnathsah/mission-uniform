import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/theme/mission_theme.dart';
import '../../core/widgets/animated_reveal.dart';
import '../../core/widgets/metric_card.dart';
import '../../core/widgets/section_header.dart';
import '../recruitment/recruitment_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenActivity,
    required this.onOpenStudy,
    required this.onOpenMissions,
  });
  final VoidCallback onOpenActivity;
  final VoidCallback onOpenStudy;
  final VoidCallback onOpenMissions;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, double> _summary = {
    'distanceKm': 0,
    'durationHours': 0,
    'sessions': 0,
  };
  List<Map<String, Object?>> _missions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final summary = await AppDatabase.instance.weeklyActivitySummary();
    final missions = await AppDatabase.instance.todayMissions();
    if (mounted)
      setState(() {
        _summary = summary;
        _missions = missions;
      });
  }

  @override
  Widget build(BuildContext context) {
    final complete = _missions
        .where((m) => (m['completed'] as int) == 1)
        .length;
    final total = _missions.length;
    final progress = total == 0 ? 0.0 : complete / total;
    return Scaffold(
      body: RefreshIndicator(
        color: MissionColors.primary,
        onRefresh: _load,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: MissionColors.primary.withOpacity(.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.shield_moon_rounded,
                          color: MissionColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MISSION UNIFORM',
                            style: TextStyle(
                              letterSpacing: 2.1,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: MissionColors.text,
                            ),
                          ),
                          Text(
                            'PERSONAL PERFORMANCE SYSTEM',
                            style: TextStyle(
                              letterSpacing: 1.1,
                              fontSize: 8,
                              color: MissionColors.dim,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: MissionColors.surface,
                          border: Border.all(color: MissionColors.line),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: MissionColors.muted,
                          size: 19,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  AnimatedReveal(
                    child: _hero(context, progress, complete, total),
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'THIS WEEK'),
                  const SizedBox(height: 11),
                  AnimatedReveal(
                    delay: 90,
                    child: Row(
                      children: [
                        Expanded(
                          child: MetricCard(
                            label: 'Distance',
                            value: _summary['distanceKm']!.toStringAsFixed(1),
                            unit: 'KM',
                            icon: Icons.route_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: MetricCard(
                            label: 'Sessions',
                            value: _summary['sessions']!.toStringAsFixed(0),
                            unit: 'TOTAL',
                            icon: Icons.bolt_rounded,
                            accent: MissionColors.mint,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: MetricCard(
                            label: 'Training',
                            value: _summary['durationHours']!.toStringAsFixed(
                              1,
                            ),
                            unit: 'HRS',
                            icon: Icons.timer_outlined,
                            accent: MissionColors.amber,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  SectionHeader(title: 'QUICK ACCESS'),
                  const SizedBox(height: 11),
                  AnimatedReveal(
                    delay: 150,
                    child: Row(
                      children: [
                        Expanded(
                          child: _quickAction(
                            icon: Icons.directions_run_rounded,
                            title: 'Track activity',
                            sub: 'Run · Walk · Cycle',
                            onTap: widget.onOpenActivity,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _quickAction(
                            icon: Icons.auto_stories_rounded,
                            title: 'Study session',
                            sub: 'Practice & revise',
                            onTap: widget.onOpenStudy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      const Expanded(
                        child: SectionHeader(title: 'TODAY\'S MISSION'),
                      ),
                      TextButton(
                        onPressed: widget.onOpenMissions,
                        child: const Text(
                          'View all',
                          style: TextStyle(
                            color: MissionColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  AnimatedReveal(
                    delay: 210,
                    child: _missionPreview(context, complete, total),
                  ),
                  const SizedBox(height: 23),
                  AnimatedReveal(delay: 270, child: _recruitmentCard(context)),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'DISCIPLINE IS BUILT ONE DAY AT A TIME',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.5,
                        color: MissionColors.dim,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero(
    BuildContext context,
    double progress,
    int complete,
    int total,
  ) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF263D2C), Color(0xFF15241A), Color(0xFF111915)],
      ),
      border: Border.all(color: const Color(0xFF405B43)),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -30,
          top: -45,
          child: CustomPaint(
            size: const Size(230, 230),
            painter: _ContourPainter(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(21),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: MissionColors.primary.withOpacity(.13),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.circle,
                          color: MissionColors.primary,
                          size: 6,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'YOUR JOURNEY',
                          style: TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w800,
                            color: MissionColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.north_east_rounded,
                    color: Color(0xFF9DB99C),
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Show up.\nMove forward.',
                style: Theme.of(
                  context,
                ).textTheme.headlineLarge?.copyWith(fontSize: 34, height: 1.03),
              ),
              const SizedBox(height: 9),
              const Text(
                'Your fitness, preparation and progress —\nconnected in one place.',
                style: TextStyle(
                  color: Color(0xFFB6C5B6),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 23),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DAILY COMPLETION',
                          style: TextStyle(
                            color: Color(0xFF9DB19D),
                            fontSize: 9,
                            letterSpacing: 1.3,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '$complete / $total missions',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: Colors.white.withOpacity(.12),
                            color: MissionColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 22),
                  SizedBox(
                    width: 62,
                    height: 62,
                    child: CustomPaint(
                      painter: _ProgressRing(progress: progress),
                      child: Center(
                        child: Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: MissionColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _quickAction({
    required IconData icon,
    required String title,
    required String sub,
    required VoidCallback onTap,
  }) => Material(
    color: MissionColors.surface,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: MissionColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: MissionColors.primary.withOpacity(.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: MissionColors.primary, size: 20),
            ),
            const SizedBox(height: 17),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              sub,
              style: const TextStyle(color: MissionColors.muted, fontSize: 10),
            ),
            const SizedBox(height: 7),
            const Align(
              alignment: Alignment.centerRight,
              child: Icon(
                Icons.arrow_forward_rounded,
                color: MissionColors.dim,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _missionPreview(
    BuildContext context,
    int complete,
    int total,
  ) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: MissionColors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: MissionColors.line),
    ),
    child: Column(
      children: [
        if (_missions.isEmpty)
          const Text(
            'Your missions will appear here.',
            style: TextStyle(color: MissionColors.muted),
          )
        else
          ..._missions.take(2).map((mission) {
            final done = (mission['completed'] as int) == 1;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Icon(
                    done ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: 18,
                    color: done ? MissionColors.primary : MissionColors.dim,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      mission['title'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: done ? MissionColors.dim : MissionColors.text,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  Text(
                    (mission['category'] as String).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 8,
                      letterSpacing: .8,
                      color: MissionColors.dim,
                    ),
                  ),
                ],
              ),
            );
          }),
        if (total > 2)
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '+ ${total - 2} more',
              style: const TextStyle(
                color: MissionColors.primary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    ),
  );

  Widget _recruitmentCard(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(21),
    onTap: () => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const RecruitmentScreen())),
    child: Ink(
      decoration: BoxDecoration(
        color: MissionColors.surfaceRaised,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: MissionColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: MissionColors.amber.withOpacity(.13),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.shield_outlined,
                color: MissionColors.amber,
              ),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recruitment tracker',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Explore your target pathways and official portals',
                    style: TextStyle(fontSize: 10, color: MissionColors.muted),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: MissionColors.dim,
            ),
          ],
        ),
      ),
    ),
  );
}

class _ProgressRing extends CustomPainter {
  _ProgressRing({required this.progress});
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = size.width / 2 - 4;
    final base = Paint()
      ..color = Colors.white.withOpacity(.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    final active = Paint()
      ..color = MissionColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, base);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708,
      6.2832 * progress,
      false,
      active,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRing oldDelegate) =>
      oldDelegate.progress != progress;
}

class _ContourPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB7E477).withOpacity(.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 8; i++) {
      final rect = Rect.fromLTWH(
        i * 8.0,
        i * 8.0,
        size.width - i * 16.0,
        size.height - i * 16.0,
      );
      canvas.drawOval(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
