import 'package:material_ui/material_ui.dart';
import '../../core/theme/mission_theme.dart';
import '../home/home_screen.dart';
import '../activity/activity_screen.dart';
import '../study/study_screen.dart';
import '../missions/missions_screen.dart';
import '../profile/profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.languageCode,
    required this.onLanguageChanged,
  });
  final String languageCode;
  final ValueChanged<String> onLanguageChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  String _label(String en, String hi, String as) {
    if (widget.languageCode == 'hi') return hi;
    if (widget.languageCode == 'as') return as;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onOpenActivity: () => setState(() => _index = 1),
        onOpenStudy: () => setState(() => _index = 2),
        onOpenMissions: () => setState(() => _index = 3),
      ),
      const ActivityScreen(),
      const StudyScreen(),
      const MissionsScreen(),
      ProfileScreen(
        languageCode: widget.languageCode,
        onLanguageChanged: widget.onLanguageChanged,
      ),
    ];
    final labels = [
      _label('Home', 'होम', 'মুখ্য পৃষ্ঠা'),
      _label('Activity', 'गतिविधि', 'কাৰ্যকলাপ'),
      _label('Study', 'पढ़ाई', 'অধ্যয়ন'),
      _label('Missions', 'लक्ष्य', 'লক্ষ্য'),
      _label('Profile', 'प्रोफ़ाइल', 'প্ৰফাইল'),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(13, 0, 13, 9),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          decoration: BoxDecoration(
            color: MissionColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: MissionColors.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 25,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: List.generate(5, (i) {
              final selected = i == _index;
              final icons = [
                Icons.grid_view_rounded,
                Icons.directions_run_rounded,
                Icons.menu_book_rounded,
                Icons.flag_rounded,
                Icons.person_rounded,
              ];
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _index = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF293B2B)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedScale(
                          scale: selected ? 1.08 : 1,
                          duration: const Duration(milliseconds: 220),
                          child: Icon(
                            icons[i],
                            color: selected
                                ? MissionColors.primary
                                : MissionColors.dim,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: selected
                                ? MissionColors.primary
                                : MissionColors.dim,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
