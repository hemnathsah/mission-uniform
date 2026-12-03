import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/services/update_service.dart';
import '../../core/theme/mission_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.languageCode,
    required this.onLanguageChanged,
  });
  final String languageCode;
  final ValueChanged<String> onLanguageChanged;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _version = '0.1.0';
  bool _checking = false;
  @override
  void initState() {
    super.initState();
    UpdateService.installedVersion().then((v) {
      if (mounted) setState(() => _version = v);
    });
  }

  Future<void> _checkUpdates() async {
    setState(() => _checking = true);
    await UpdateService.checkForUpdates(context);
    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile & settings')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF263C2B), Color(0xFF151F18)],
            ),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: const Color(0xFF40543F)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: MissionColors.primary.withOpacity(.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: MissionColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR MISSION PROFILE',
                      style: TextStyle(
                        fontSize: 9,
                        color: MissionColors.primary,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Personal training space',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Your information stays on this device for now.',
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
        const SizedBox(height: 24),
        const _GroupTitle('PREFERENCES'),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: MissionColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: MissionColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'App language',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  _languageChip('en', 'English'),
                  _languageChip('as', 'অসমীয়া'),
                  _languageChip('hi', 'हिन्दी'),
                ],
              ),
              const SizedBox(height: 7),
              const Text(
                'Navigation and selected labels are translated in this starter. Full lesson and recruitment translations will be added with reviewed content.',
                style: TextStyle(
                  fontSize: 9,
                  height: 1.4,
                  color: MissionColors.dim,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 23),
        const _GroupTitle('APPLICATION'),
        _settingTile(
          Icons.system_update_alt_rounded,
          'Check for updates',
          'Current version v$_version',
          trailing: _checking
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(
                  Icons.chevron_right_rounded,
                  color: MissionColors.dim,
                ),
          onTap: _checking ? null : _checkUpdates,
        ),
        _settingTile(
          Icons.storage_rounded,
          'Local storage',
          'Offline-first · SQLite database',
          onTap: () => _message(
            'Your activity and mission data are stored locally on this device.',
          ),
        ),
        _settingTile(
          Icons.cloud_off_rounded,
          'Cloud synchronisation',
          'Not enabled in this release',
          onTap: () => _message(
            'Cloud synchronisation is intentionally deferred to keep this release free and offline-first.',
          ),
        ),
        _settingTile(
          Icons.privacy_tip_outlined,
          'Privacy',
          'GPS routes stay on this phone',
          onTap: () => _message(
            'Location is requested only when you start a GPS activity.',
          ),
        ),
        const SizedBox(height: 23),
        const _GroupTitle('PROJECT'),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: MissionColors.surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: MissionColors.line),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MISSION UNIFORM',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.6,
                  color: MissionColors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Built for consistency, readiness and steady progress.',
                style: TextStyle(
                  fontSize: 10,
                  color: MissionColors.muted,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 9),
              Text(
                'Private personal application · Zero paid services',
                style: TextStyle(fontSize: 9, color: MissionColors.dim),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _languageChip(String code, String label) {
    final selected = widget.languageCode == code;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) async {
        widget.onLanguageChanged(code);
        await AppDatabase.instance.setSetting('language', code);
      },
      selectedColor: MissionColors.primary.withOpacity(.16),
      backgroundColor: MissionColors.surfaceRaised,
      side: BorderSide(
        color: selected ? MissionColors.primary : MissionColors.line,
      ),
      labelStyle: TextStyle(
        fontSize: 10,
        color: selected ? MissionColors.primary : MissionColors.muted,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _settingTile(
    IconData icon,
    String title,
    String subtitle, {
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      child: Material(
        color: MissionColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: MissionColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          dense: true,
          leading: Icon(icon, color: MissionColors.primary, size: 19),
          title: Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(fontSize: 9, color: MissionColors.muted),
          ),
          trailing:
              trailing ??
              const Icon(
                Icons.chevron_right_rounded,
                color: MissionColors.dim,
                size: 18,
              ),
        ),
      ),
    );
  }

  void _message(String value) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(value)));
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 9,
        color: MissionColors.dim,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
