// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:crypto/crypto.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/repository/auth_repo.dart';
import 'package:zeina/feature/cart/controller/carts_ctrl.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/feature/user_dash/controller/dash_ctrl.dart';
import 'package:zeina/feature/user_dash/provider/user_dash_provider.dart';
import 'package:zeina/models/auth/auth_model.dart';
import 'package:zeina/models/base/api_res_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

final acceptedTNCProvider = Provider<bool>((ref) {
  return ref.watch(authRepoProvider).didAcceptedTNC() ?? false;
});

final authCtrlProvider = NotifierProvider<AuthCtrlNotifier, bool>(AuthCtrlNotifier.new);

class AuthCtrlNotifier extends Notifier<bool> {
  @override
  bool build() {
    Logger('auth init', 'AuthCtrl');
    final loggedIn = _repo.getAccessToken();
    final isLoggedIn = loggedIn != null;
    _setupFireMsg(isLoggedIn);
    return isLoggedIn;
  }

  Future<void> _setupFireMsg(bool isLoggedIn) async {
    final fcm = FireMessage.instance;
    await fcm?.updateServerToken(isLoggedIn);
  }

  AuthRepo get _repo => ref.watch(authRepoProvider);

  /// Returns [true] if otp verification is needed
  Future<bool> _etherFold(
    Either<Failure, ApiResponse<AuthAccessToken>> res,
  ) async {
    return await res.fold(
      (l) async {
        Toaster.showError(l);
        state = false;
        return false;
      },
      (r) async {
        var accessToken = r.data.accessToken;
        if (accessToken != null) {
          await _repo.setAccessToken(accessToken);
          Toaster.showSuccess(r.message);
          state = true;
          await ref.read(userDashCtrlProvider.notifier).reload();
          ref.read(cartCtrlProvider.notifier).transferFromGuest();
          return false;
        } else {
          Toaster.showInfo(r.data.message);
          return true;
        }
      },
    );
  }

  /// Returns [true] when the code was right and the person is signed in.
  Future<bool> verifyOTP(String otp, {String? identifier}) async {
    final res = await _repo.verifyOTP(otp, identifier: identifier);
    await _etherFold(res);
    return state;
  }

  Future<bool> forgetPassword(String email) async {
    final res = await _repo.forgetPassword(email);
    return res.fold(
      (l) {
        Toaster.showError(l);
        return false;
      },
      (r) {
        Toaster.showSuccess(r.data.message);
        return true;
      },
    );
  }

  Future<bool> passwordResetVerification(String email, String otp) async {
    final res = await _repo.passwordResetVerification(email, otp);
    return res.fold(
      (l) {
        Toaster.showError(l);
        return false;
      },
      (r) {
        Toaster.showSuccess(r.data.message);
        return true;
      },
    );
  }

  Future<bool> resetPassword(
    String email,
    String otp,
    String password,
    String confirm,
  ) async {
    final res = await _repo.resetPassword(email, otp, password, confirm);
    return res.fold(
      (l) {
        Toaster.showError(l);
        return false;
      },
      (r) {
        Toaster.showSuccess(r.data.message);
        return true;
      },
    );
  }

  Future<void> setWildAccessToken(String accessToken) async {
    await _repo.setAccessToken(accessToken);
    await ref.read(userDashCtrlProvider.notifier).reload();
    state = true;
  }

  Future<void> updatePassword(Map<String, dynamic> passwords) async {
    final res = await _repo.updatePassword(passwords);

    res.fold(
      (l) => Toaster.showError(l),
      (r) => Toaster.showSuccess(r.message),
    );
  }

  Future<bool> manualLogin(String email, String pass) async {
    final res = await _repo.login(email: email, pass: pass);

    return await _etherFold(res);
  }

  static bool _googleInitialized = false;

  Future<void> googleLogin(BuildContext context) async {
    try {
      final sCID = ref.read(
        settingsProvider.select((x) => x?.settings.googleOAuth?.gClientId),
      );
      // google_sign_in 7: one shared instance, initialised once per app run.
      final googleSignIn = GoogleSignIn.instance;
      if (!_googleInitialized) {
        await googleSignIn.initialize(
          clientId: Platform.isIOS ? clientIdIOS : null,
          // Android (Credential Manager) also needs the web client id.
          serverClientId: (sCID?.isNotEmpty ?? false) ? sCID : null,
        );
        _googleInitialized = true;
      }

      final GoogleSignInAccount googleAccount;
      try {
        googleAccount = await googleSignIn.authenticate();
      } on GoogleSignInException catch (e) {
        if (e.code != GoogleSignInExceptionCode.canceled && context.mounted) {
          Toaster.showError(context.tr.something_went_wrong);
        }
        state = false;
        return;
      }

      // The server checks this Google ID token with Google and takes the
      // email from it, so a client cannot claim someone else's email.
      final idToken = googleAccount.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        Toaster.showError(TR.current.something_went_wrong);
        state = false;
        return;
      }

      final res = await _repo.login(
        email: googleAccount.email,
        type: LoginType.oAuth,
        oAuthId: idToken,
        provider: 'google',
      );

      await _etherFold(res);
    } on Exception catch (e) {
      Toaster.showError(e.toString());
    }
  }

  /// Sign in with Apple (iOS). The server checks the identity token with
  /// Apple's keys, the app's bundle id and this nonce.
  Future<void> appleLogin(BuildContext context) async {
    try {
      final random = Random.secure();
      const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final rawNonce = List.generate(32, (_) => chars[random.nextInt(chars.length)]).join();

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      );

      final idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) {
        Toaster.showError(TR.current.something_went_wrong);
        state = false;
        return;
      }
      // Apple gives the name only the first time the user signs in.
      final name =
          [credential.givenName, credential.familyName].whereType<String>().where((e) => e.trim().isNotEmpty).join(' ');

      final res = await _repo.login(
        email: credential.email ?? '',
        type: LoginType.oAuth,
        oAuthId: idToken,
        provider: 'apple',
        nonce: rawNonce,
        name: name,
        // Lets the server end the link at Apple if the account is deleted.
        authorizationCode: credential.authorizationCode,
      );

      await _etherFold(res);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code != AuthorizationErrorCode.canceled && context.mounted) {
        Toaster.showError(context.tr.something_went_wrong);
      }
      state = false;
    } on Exception catch (e) {
      Toaster.showError(e.toString());
    }
  }

  /// The user chose the web page; don't ask again until the app restarts.
  bool _fbWebAccepted = false;

  /// [true]: open Settings, [false]: go on with the web page, null: closed.
  Future<bool?> _askFacebookTracking(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr.fb_tracking_title),
        content: SingleChildScrollView(child: Text(context.tr.fb_tracking_body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr.continue_on_web),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr.open_settings_btn),
          ),
        ],
      ),
    );
  }

  Future<void> facebookLogin(BuildContext context) async {
    try {
      // Classic login on iOS (the plugin's default is Limited Login, which
      // always opens a web page and never the Facebook app). If iOS still
      // hands back a limited token, the server checks it with this nonce.
      final random = Random.secure();
      const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final rawNonce = List.generate(32, (_) => chars[random.nextInt(chars.length)]).join();

      // On iPhone, Facebook only switches to its own (already signed-in) app
      // when the user allows tracking; otherwise it falls back to the web page.
      if (Platform.isIOS) {
        try {
          var status = await AppTrackingTransparency.trackingAuthorizationStatus;
          if (status == TrackingStatus.notDetermined) {
            status = await AppTrackingTransparency.requestTrackingAuthorization();
          }
          // iOS asks only once, and never when tracking requests are off for the
          // whole phone. Say why the web page would open and how to change it.
          if (status == TrackingStatus.denied &&
              !_fbWebAccepted &&
              context.mounted) {
            final choice = await _askFacebookTracking(context);
            if (choice == null) return;
            if (choice) {
              await launchUrl(Uri.parse('app-settings:'));
              return;
            }
            _fbWebAccepted = true;
          }
        } catch (_) {}
      }

      final result = await FacebookAuth.instance.login(
        loginTracking: LoginTracking.enabled,
        nonce: rawNonce,
      );
      if (result.status != LoginStatus.success) {
        Toaster.showError(
          TR.current.something_went_wrong,
        );
        return;
      }
      final accessToken = result.accessToken!;
      final limited = accessToken.type == AccessTokenType.limited;
      final userData = limited ? <String, dynamic>{} : await FacebookAuth.instance.getUserData();

      final res = await _repo.login(
        email: userData['email'] ?? '',
        type: LoginType.oAuth,
        oAuthId: accessToken.tokenString,
        provider: 'facebook',
        nonce: limited ? rawNonce : '',
      );

      await _etherFold(res);
    } on Exception catch (e) {
      Toaster.showError(e.toString());
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String phone,
    required String pass,
    required String confirmPass,
  }) async {
    if (!didAcceptTNC()) {
      Toaster.showError(TR.current.accept_terms_first);
      return false;
    }
    final res = await _repo.signUp(name, email, phone, pass, confirmPass);
    return await _etherFold(res);
  }

  Future<void> _googleLogOut() async {
    if (!_googleInitialized) return;
    await GoogleSignIn.instance.signOut();
  }

  Future<void> _fbLogOut() async {
    await FacebookAuth.instance.logOut();
  }

  bool _expiring = false;

  /// The server no longer accepts the saved session. Signs out on this device
  /// only: asking the server to log out would be refused the same way, again
  /// and again. Does nothing when nobody is signed in.
  Future<void> sessionExpired() async {
    if (_expiring || _repo.getAccessToken() == null) return;
    _expiring = true;
    try {
      await _cleanUp();
      Toaster.showError(TR.current.session_expired);
    } finally {
      _expiring = false;
    }
  }

  Future<void> logOut() async {
    await _googleLogOut();
    await _fbLogOut();
    final res = await _repo.logOut();
    res.fold(
      (l) {
        state = false;
        Toaster.showError(l);
      },
      (r) {
        state = true;
        Toaster.showSuccess(r.message);
      },
    );
    await _cleanUp();
  }

  /// Deletes the account on the server, then signs out on this device.
  /// Returns true when the account was deleted.
  Future<bool> deleteAccount() async {
    final res = await _repo.deleteAccount();
    return await res.fold(
      (l) async {
        Toaster.showError(l);
        return false;
      },
      (r) async {
        await _googleLogOut();
        await _fbLogOut();
        await _cleanUp();
        state = true;
        Toaster.showSuccess(r.data.message);
        return true;
      },
    );
  }

  Future<void> _cleanUp() async {
    final pref = ref.watch(sharedPrefProvider);
    await pref.remove(CachedKeys.userDash);
    await _repo.clearAccessToken();
    await _repo.resetTNCAcceptance();
    ref.invalidate(acceptedTNCProvider);
    ref.invalidate(userDashProvider);
    ref.invalidateSelf();
  }

  clearPref() async => await _repo.clearPref();

  Future<void> toggleTNCCheck(bool value) async {
    await _repo.setTNCAcceptance(value);
    ref.invalidate(acceptedTNCProvider);
  }

  bool didAcceptTNC() {
    final tncPage = ref.read(settingsProvider.select((x) => x?.tncPage));

    if (tncPage == null) return true;
    return ref.refresh(acceptedTNCProvider);
  }
}
