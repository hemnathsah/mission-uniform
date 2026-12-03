import 'package:material_ui/material_ui.dart';
import '../../core/theme/mission_theme.dart';

class RecruitmentScreen extends StatelessWidget {
  const RecruitmentScreen({super.key});
  static const targets = [
    ('Assam Police', 'State police recruitment', Icons.local_police_outlined),
    ('SSC GD / CAPF', 'Central Armed Police Forces', Icons.shield_outlined),
    (
      'Indian Army / Agniveer',
      'Army recruitment pathways',
      Icons.military_tech_outlined,
    ),
    (
      'Assam Rifles',
      'Rifleman and other notified roles',
      Icons.verified_user_outlined,
    ),
    (
      'Indian Air Force',
      'Agniveervayu and other pathways',
      Icons.flight_outlined,
    ),
    ('Indian Navy', 'Agniveer and other pathways', Icons.sailing_outlined),
    (
      'Assam Forest Department',
      'Forest Guard and Forester roles',
      Icons.forest_outlined,
    ),
    (
      'Other government jobs',
      'Additional notified public-service pathways',
      Icons.account_balance_outlined,
    ),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Recruitment pathways')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 25),
      children: [
        const Text(
          'YOUR TARGETS',
          style: TextStyle(
            color: MissionColors.primary,
            fontSize: 10,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Keep every route in view.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Your selected pathways are listed below. This starter screen does not claim that a particular vacancy is currently open or that you meet its eligibility criteria.',
          style: TextStyle(
            color: MissionColors.muted,
            fontSize: 11,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 19),
        ...targets.map(
          (t) => Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MissionColors.surface,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: MissionColors.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: MissionColors.primary.withOpacity(.1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(t.$3, color: MissionColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.$1,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        t.$2,
                        style: const TextStyle(
                          fontSize: 9,
                          color: MissionColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.bookmark_border_rounded,
                  color: MissionColors.dim,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: MissionColors.surfaceRaised,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: MissionColors.line),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: MissionColors.amber,
                size: 18,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Next milestone: add notification-specific age, education, PET/PST and medical criteria with official PDF references and verification dates. Eligibility must be assessed separately for each notification.',
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.5,
                    color: MissionColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
