import 'package:zeina/_core/strings/endpoints.dart';
import 'package:zeina/feature/settings/controller/settings_ctrl.dart';
import 'package:zeina/routes/go_route_name.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

// The package's default probes are public demo APIs (dummyapi.online,
// jsonplaceholder, fakestoreapi) that are often unreachable, which showed the
// "no internet" page on working connections. Probe our own server first, then
// two well-known hosts; any HTTP answer from any of them means we are online.
final _connectionChecker = InternetConnectionChecker.createInstance(
  addresses: [
    AddressCheckOption(uri: Uri.parse(Endpoints.baseUrl)),
    AddressCheckOption(uri: Uri.parse('https://www.google.com/generate_204')),
    AddressCheckOption(uri: Uri.parse('https://one.one.one.one')),
  ],
);

final connectionProvider = StreamProvider<bool>((ref) async* {
  yield* _connectionChecker.onStatusChange.asyncMap((event) async {
    // "slow" is still a working connection.
    if (event != InternetConnectionStatus.disconnected) return true;
    // Right after the app returns from the background the network can need a
    // moment to wake up, so one failed probe is not proof of being offline.
    for (final wait in const [Duration(seconds: 2), Duration(seconds: 4)]) {
      await Future<void>.delayed(wait);
      if (await _connectionChecker.hasConnection) return true;
    }
    return false;
  });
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
      if (!isConnected) status = ServerStatus.noInternet;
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
