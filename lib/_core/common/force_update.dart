import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeina/_core/l10n/gen_/l10n.dart';

/// Forces the newest store version, with no admin-panel setting:
///
/// * Android: Google Play's in-app update (immediate, full screen). If the
///   person backs out, a blocking screen stays until they update.
/// * iOS: compares with the App Store version (iTunes lookup) and shows a
///   blocking screen that opens the App Store.
///
/// Checked at start and whenever the app comes back to the foreground.
/// Builds not installed from the store (sideloaded APK, TestFlight, debug)
/// simply see no update.
class ForceUpdateGate extends StatefulWidget {
  const ForceUpdateGate({super.key, required this.child});

  final Widget child;

  @override
  State<ForceUpdateGate> createState() => _ForceUpdateGateState();
}

class _ForceUpdateGateState extends State<ForceUpdateGate> with WidgetsBindingObserver {
  static const _minInterval = Duration(minutes: 30);

  DateTime? _lastCheck;
  bool _checking = false;

  /// Non-null while an update is required: where the button sends the person.
  Uri? _storeUrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check(force: _storeUrl != null);
  }

  Future<void> _check({bool force = false}) async {
    if (kDebugMode || kIsWeb || _checking) return;
    final now = DateTime.now();
    if (!force && _lastCheck != null && now.difference(_lastCheck!) < _minInterval) return;
    _checking = true;
    _lastCheck = now;
    try {
      final Uri? url;
      if (Platform.isAndroid) {
        url = await _checkAndroid();
      } else if (Platform.isIOS) {
        url = await _checkIos();
      } else {
        url = null;
      }
      if (mounted) setState(() => _storeUrl = url);
    } catch (_) {
      // No network, not installed from the store, store hiccup: never block on errors.
    } finally {
      _checking = false;
    }
  }

  Future<Uri?> _checkAndroid() async {
    final info = await InAppUpdate.checkForUpdate();
    final pending = info.updateAvailability == UpdateAvailability.updateAvailable ||
        info.updateAvailability == UpdateAvailability.developerTriggeredUpdateInProgress;
    if (!pending) return null;

    if (info.immediateUpdateAllowed) {
      final result = await InAppUpdate.performImmediateUpdate();
      // On success Play restarts the app on the new version.
      if (result == AppUpdateResult.success) return null;
    }

    final pkg = (await PackageInfo.fromPlatform()).packageName;
    return Uri.parse('https://play.google.com/store/apps/details?id=$pkg');
  }

  Future<Uri?> _checkIos() async {
    final pkg = await PackageInfo.fromPlatform();
    // Egypt store first (the app's market), then the default store.
    for (final country in const ['eg', '']) {
      final uri = Uri.https('itunes.apple.com', '/lookup', {
        'bundleId': pkg.packageName,
        if (country.isNotEmpty) 'country': country,
        't': DateTime.now().millisecondsSinceEpoch.toString(),
      });
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      try {
        final req = await client.getUrl(uri);
        final res = await req.close().timeout(const Duration(seconds: 10));
        if (res.statusCode != 200) continue;
        final body = jsonDecode(await res.transform(utf8.decoder).join()) as Map<String, dynamic>;
        final results = (body['results'] as List?) ?? const [];
        if (results.isEmpty) continue;
        final app = results.first as Map<String, dynamic>;
        final storeVersion = app['version']?.toString() ?? '';
        final url = app['trackViewUrl']?.toString();
        if (url == null || !_isNewer(storeVersion, pkg.version)) return null;
        return Uri.parse(url);
      } finally {
        client.close(force: true);
      }
    }
    return null;
  }

  /// True when [store] is a higher x.y.z than [installed].
  static bool _isNewer(String store, String installed) {
    List<int> parts(String v) => v.split('+').first.split('.').map((e) => int.tryParse(e.trim()) ?? 0).toList();
    final a = parts(store), b = parts(installed);
    for (var i = 0; i < 3; i++) {
      final x = i < a.length ? a[i] : 0, y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }

  Future<void> _update() async {
    if (Platform.isAndroid) {
      try {
        final info = await InAppUpdate.checkForUpdate();
        if (info.immediateUpdateAllowed) {
          final result = await InAppUpdate.performImmediateUpdate();
          if (result == AppUpdateResult.success) return;
        }
      } catch (_) {}
    }
    final url = _storeUrl;
    if (url != null) await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (_storeUrl == null) return widget.child;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(child: _UpdateRequiredScreen(onUpdate: _update)),
      ],
    );
  }
}

class _UpdateRequiredScreen extends StatelessWidget {
  const _UpdateRequiredScreen({required this.onUpdate});

  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      child: Material(
        color: theme.colorScheme.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.system_update_rounded, size: 72, color: theme.colorScheme.primary),
                const SizedBox(height: 24),
                Text(
                  TR.current.update_required_title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  TR.current.update_required_message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onUpdate,
                    child: Text(TR.current.update_now),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
