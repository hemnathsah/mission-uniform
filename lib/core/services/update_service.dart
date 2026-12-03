import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/mission_theme.dart';

class UpdateService {
  static const String githubOwner = 'REPLACE_WITH_GITHUB_OWNER';
  static const String githubRepo = 'REPLACE_WITH_REPOSITORY';
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {'Accept': 'application/vnd.github+json'},
    ),
  );

  static Future<String> installedVersion() async =>
      (await PackageInfo.fromPlatform()).version;

  static Future<void> checkForUpdates(BuildContext context) async {
    if (githubOwner.startsWith('REPLACE_') ||
        githubRepo.startsWith('REPLACE_')) {
      _message(
        context,
        'Update checking is ready, but the GitHub owner and repository still need to be configured.',
      );
      return;
    }
    try {
      final info = await PackageInfo.fromPlatform();
      final response = await _dio.get<Map<String, dynamic>>(
        'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest',
      );
      final release = response.data;
      if (release == null) {
        _message(context, 'GitHub returned no release information.');
        return;
      }
      final tag = (release['tag_name'] ?? '').toString().replaceFirst(
        RegExp(r'^v'),
        '',
      );
      final notes = (release['body'] ?? 'No release notes were provided.')
          .toString();
      final page = (release['html_url'] ?? '').toString();
      final assets = release['assets'] as List<dynamic>? ?? const [];
      String? apk;
      for (final value in assets) {
        if (value is Map<String, dynamic> &&
            (value['name'] ?? '').toString().toLowerCase().endsWith('.apk')) {
          apk = (value['browser_download_url'] ?? '').toString();
          break;
        }
      }
      if (_compare(tag, info.version) <= 0) {
        _message(context, 'Mission Uniform is up to date (v${info.version}).');
        return;
      }
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: MissionColors.surfaceRaised,
          title: Text(
            'Update available · v$tag',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Text(
              'Installed: v${info.version}\n\n$notes\n\nThe APK will open in your browser. Android will ask you to confirm installation.',
              style: const TextStyle(
                color: MissionColors.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final uri = Uri.tryParse(apk ?? page);
                if (uri == null) {
                  _message(context, 'The release link is invalid.');
                  return;
                }
                final opened = await launchUrl(
                  uri,
                  mode: LaunchMode.externalApplication,
                );
                if (!opened && context.mounted)
                  _message(context, 'Could not open the release link.');
              },
              child: Text(apk == null ? 'View release' : 'Download update'),
            ),
          ],
        ),
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      _message(
        context,
        code == 404
            ? 'No public GitHub release was found yet.'
            : 'Could not check updates. Check your internet connection.',
      );
    } catch (_) {
      _message(context, 'Update check failed. Please try again.');
    }
  }

  static int _compare(String a, String b) {
    List<int> split(String value) => value
        .split('+')
        .first
        .split('-')
        .first
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    final x = split(a);
    final y = split(b);
    final length = x.length > y.length ? x.length : y.length;
    for (var i = 0; i < length; i++) {
      final left = i < x.length ? x[i] : 0;
      final right = i < y.length ? y[i] : 0;
      if (left != right) return left.compareTo(right);
    }
    return 0;
  }

  static void _message(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
