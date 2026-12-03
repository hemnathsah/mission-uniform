import 'package:material_ui/material_ui.dart';
import 'features/shell/app_shell.dart';
import 'core/theme/mission_theme.dart';
import 'core/database/app_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MissionUniformApp());
}

class MissionUniformApp extends StatefulWidget {
  const MissionUniformApp({super.key});

  @override
  State<MissionUniformApp> createState() => _MissionUniformAppState();
}

class _MissionUniformAppState extends State<MissionUniformApp> {
  String _language = 'en';

  @override
  void initState() {
    super.initState();
    _restoreLanguage();
  }

  Future<void> _restoreLanguage() async {
    try {
      final saved = await AppDatabase.instance.getSetting('language');
      if (saved != null && mounted) setState(() => _language = saved);
    } catch (_) {
      // A fresh install starts in English.
    }
  }

  void setLanguage(String language) => setState(() => _language = language);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mission Uniform',
      debugShowCheckedModeBanner: false,
      theme: MissionTheme.dark,
      darkTheme: MissionTheme.dark,
      themeMode: ThemeMode.dark,
      home: AppShell(languageCode: _language, onLanguageChanged: setLanguage),
    );
  }
}
