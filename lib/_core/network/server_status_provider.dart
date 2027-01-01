import 'dart:io';

import 'package:zeina/_core/_core.dart';
import 'package:zeina/locator.dart';
import 'package:zeina/feature/settings/controller/settings_ctrl.dart';
import 'package:zeina/routes/go_route_name.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// One small file of our own first, then a well-known host; any HTTP answer from
// either means we are online. (The package asks its own list every 5 seconds,
// which used the person's internet and battery all day.)
Future<bool> _isOnline() async {
  final ours = Uri.parse(Endpoints.baseUrl).replace(path: '/robots.txt');
  for (final uri in [ours, Uri.parse('https://www.google.com/generate_204')]) {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client.headUrl(uri).timeout(const Duration(seconds: 8));
      await request.close().timeout(const Duration(seconds: 8));
      return true;
    } catch (_) {
      // Try the next one.
    } finally {
      client.close(force: true);
    }
  }
  return false;
}

final connectionProvider = StreamProvider<bool>((ref) async* {
  while (true) {
    var online = await _isOnline();
    // Right after the app returns from the background the network can need a
    // moment to wake up, so one failed probe is not proof of being offline.
    for (final wait in const [Duration(seconds: 2), Duration(seconds: 4)]) {
      if (online) break;
      await Future<void>.delayed(wait);
      online = await _isOnline();
    }
    yield online;
    await Future<void>.delayed(online ? const Duration(seconds: 60) : const Duration(seconds: 5));
  }
});

/// Checks the connection again now (used by the "retry" button).
Future<void> recheckConnection(WidgetRef ref) async {
  ref.invalidate(connectionProvider);
  ref.invalidate(serverStatusProvider);
}

final serverStatusProvider = AutoDisposeNotifierProvider<ServerStatusNotifier, ServerStatus>(ServerStatusNotifier.new);

class ServerStatusNotifier extends AutoDisposeNotifier<ServerStatus> {
  void update(int? code) {
    if (code == null) return;

    final status = ServerStatus.fromCode(code);
    if (status == state) return;

    state = status;
  }

  Future<void> retryStatusResolver() async {
    await ref.read(settingsCtrlProvider.notifier).reload();
  }

  @override
  ServerStatus build() {
    ServerStatus status = ServerStatus.active;

    final connected = ref.watch(connectionProvider);

    connected.whenData((isConnected) {
      if (isConnected) return;
      // With a saved home page the app stays open on it and only says so.
      if (locate<SharedPreferences>().containsKey(CachedKeys.home)) {
        Future.microtask(() => Toaster.showError(TR.current.check_internet));
      } else {
        status = ServerStatus.noInternet;
      }
    });

    return status;
  }
}

enum ServerStatus {
  active,
  maintenance,
  noInternet,
  invalidPurchase;

  String? get paths => switch (this) {
        ServerStatus.active => null,
        ServerStatus.maintenance => RouteNames.maintenance.path,
        ServerStatus.noInternet => RouteNames.noInternet.path,
        ServerStatus.invalidPurchase => RouteNames.invalidPurchase.path,
      };
  int? get code => switch (this) {
        active => null,
        maintenance => 1000000,
        noInternet => 0,
        invalidPurchase => 2000000,
      };

  factory ServerStatus.fromCode(int? code) => switch (code) {
        null => ServerStatus.noInternet,
        1000000 => ServerStatus.maintenance,
        2000000 => ServerStatus.invalidPurchase,
        _ => ServerStatus.active,
      };

  bool get isActive => this == ServerStatus.active;
  bool get isMaintenance => this == ServerStatus.maintenance;
  bool get isNoInternet => this == ServerStatus.noInternet;
  bool get isInvalidPurchase => this == ServerStatus.invalidPurchase;
}
