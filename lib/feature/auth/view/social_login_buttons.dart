import 'dart:io';

import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/models/models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SocialLoginButtons extends HookConsumerWidget {
  const SocialLoginButtons(this.config, {super.key});
  final ConfigModel config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authCtrl = useCallback(() => ref.read(authCtrlProvider.notifier));
    final loadingGoogle = useState(false);
    final loadingFB = useState(false);
    final loadingApple = useState(false);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (config.settings.googleOAuth != null)
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        textStyle: context.textTheme.titleSmall,
                        foregroundColor: context.colors.onSurface,
                        backgroundColor: context.colors.surfaceContainerHigh,
                        side: BorderSide.none,
                        padding: const EdgeInsets.all(10),
                      ),
                      onPressed: () async {
                        loadingGoogle.value = true;
                        await authCtrl().googleLogin(context);
                        loadingGoogle.value = false;
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (loadingGoogle.value)
                            const SizedBox(
                              height: 25,
                              width: 25,
                              child: CircularProgressIndicator(),
                            )
                          else
                            Assets.logo.google.image(height: 25, width: 25),
                          const SizedBox(width: 8),
                          Text(context.tr.google),
                        ],
                      ),
                    ),
                  ),
                ),
              if (config.settings.facebookOAuth != null || config.settings.googleOAuth != null)
                const SizedBox(width: 10),
              if (config.settings.facebookOAuth != null)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      textStyle: context.textTheme.titleSmall,
                      foregroundColor: context.colors.onSurface,
                      backgroundColor: context.colors.surfaceContainerHigh,
                      side: BorderSide.none,
                      padding: const EdgeInsets.all(10),
                    ),
                    onPressed: () async {
                      loadingFB.value = true;
                      await authCtrl().facebookLogin(context);
                      loadingFB.value = false;
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (loadingFB.value)
                          const SizedBox(
                            height: 25,
                            width: 25,
                            child: CircularProgressIndicator(),
                          )
                        else
                          Assets.logo.fb.image(height: 25, width: 25),
                        const SizedBox(width: 8),
                        Text(context.tr.facebook),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          // App Store 4.8: with Google (or Facebook) sign-in on iOS, Sign in with
          // Apple must be offered too, at least as prominently.
          if (Platform.isIOS) ...[
            if (config.settings.googleOAuth != null || config.settings.facebookOAuth != null)
              const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: loadingApple.value
                  ? const Center(child: CircularProgressIndicator())
                  : SignInWithAppleButton(
                      height: 50,
                      text: context.tr.sign_in_with_apple,
                      style: context.isDark ? SignInWithAppleButtonStyle.white : SignInWithAppleButtonStyle.black,
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      onPressed: () async {
                        loadingApple.value = true;
                        await authCtrl().appleLogin(context);
                        loadingApple.value = false;
                      },
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
