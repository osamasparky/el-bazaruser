import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/locator.dart';

void main() {
  test('an update keeps the person signed in and drops saved pages', () async {
    SharedPreferences.setMockInitialValues({
      'app_version': '1.9.6',
      PrefKeys.accessToken: 'token',
      PrefKeys.isFirst: false,
      CachedKeys.guestCart: '[]',
      CachedKeys.home: 'old page',
      CachedKeys.config: 'old settings',
    });
    PackageInfo.setMockInitialValues(
        appName: '', packageName: '', version: '1.9.7', buildNumber: '24', buildSignature: '');
    final pref = await SharedPreferences.getInstance();
    locate.registerSingleton<SharedPreferences>(pref);

    await LocalDB().resetIfNecessary();

    expect(pref.getKeys(), {'app_version', PrefKeys.accessToken, PrefKeys.isFirst, CachedKeys.guestCart});
    expect(pref.getString('app_version'), '1.9.7');
  });
}
