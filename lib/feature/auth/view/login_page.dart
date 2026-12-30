import 'dart:io';

import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/auth/view/forget_pass_dialog.dart';
import 'package:zeina/feature/auth/view/registration_page.dart';
import 'package:zeina/feature/auth/view/social_login_buttons.dart';
import 'package:zeina/feature/auth/view/tnc_accept_view.dart';
import 'package:zeina/feature/settings/controller/settings_ctrl.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/themes/eb_tokens.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class LoginPage extends HookConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authCtrl = useCallback(() => ref.read(authCtrlProvider.notifier));
    final config = ref.watch(settingsCtrlProvider);

    final emailCtrl = useTextEditingController(text: '');
    final passCtrl = useTextEditingController(text: '');
    final otpCtrl = useTextEditingController();
    final configLoaded = useState(false);

    final loadingManual = useState(false);

    final formKey = useMemoized(GlobalKey<FormBuilderState>.new);
    final showOTPBox = useState(false);
    useEffect(
      () {
        Future.delayed(0.ms, () async {
          await ref.read(settingsCtrlProvider.notifier).reloadSilently();
          configLoaded.value = true;
        });
        return null;
      },
      const [],
    );

    bool validateField() {
      final isValid = formKey.currentState?.saveAndValidate() ?? false;
      return isValid;
    }

    Future<void> doManualLogin() async {
      if (!validateField()) return;

      loadingManual.value = true;
      final value = await authCtrl().manualLogin(
        emailCtrl.text,
        passCtrl.text,
      );
      showOTPBox.value = value;
      loadingManual.value = false;
    }

    Future<void> verifyOtp() async {
      if (!validateField()) return;

      loadingManual.value = true;
      final verified = await authCtrl().verifyOTP(otpCtrl.text, identifier: emailCtrl.text);
      if (!context.mounted) return;
      showOTPBox.value = !verified;
      loadingManual.value = false;
      otpCtrl.clear();
    }

    final tr = context.tr;
    return config.when(
      error: ErrorView.withScaffold,
      loading: () => const SplashView(),
      data: (config) {
        final useEmailOTP = config.settings.emailOTP;
        final usePhoneOTP = config.settings.phoneOTP;
        final usePassword = config.settings.isPasswordEnabled;
        String fieldText = tr.email;

        if (useEmailOTP && usePhoneOTP) {
          fieldText = '${tr.email} / ${tr.phone}';
        } else if (usePhoneOTP) {
          fieldText = tr.phone;
        }

        final headerImage = config.settings.onBoarding.isNotEmpty ? config.settings.onBoarding.first.image : null;
        final fieldGap = const SizedBox(height: 16);

        // U-Login: photo header, welcome title, fields, pill buttons, social
        // pills and a "browse without an account" link (the old skip button).
        return Scaffold(
          body: RefreshIndicator(
            onRefresh: () async => ref.invalidate(settingsCtrlProvider),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                  child: SizedBox(
                    height: 240,
                    width: double.infinity,
                    child: headerImage != null
                        ? HostedImage(headerImage, fit: BoxFit.cover, height: 240, width: double.infinity)
                        : ColoredBox(
                            color: EbColors.ivory,
                            child: Center(child: Image.asset(Assets.logo.logoWhite.path, height: 120)),
                          ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.onMobile ? 16 : context.width / 5,
                    vertical: 24,
                  ),
                  child: FormBuilder(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(tr.welcomeToElBazar, style: context.textTheme.headlineSmall),
                        const SizedBox(height: 20),

                        //! Email field
                        if (!showOTPBox.value) ...[
                          Text(fieldText, style: context.textTheme.titleSmall),
                          const SizedBox(height: 8),
                          FormBuilderTextField(
                            name: 'email',
                            controller: emailCtrl,
                            autofillHints: [
                              if (useEmailOTP) ...AutoFillHintList.email,
                              if (usePhoneOTP) ...AutoFillHintList.phone
                            ],
                            keyboardType:
                                (!useEmailOTP && usePhoneOTP) ? TextInputType.phone : TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [if (!useEmailOTP && usePhoneOTP) FilteringTextInputFormatter.digitsOnly],
                            decoration: InputDecoration(
                              hintText: TR.of(context).enterFieldName(fieldText),
                            ),
                            validator: FormBuilderValidators.compose(
                              [
                                FormBuilderValidators.required(),
                                if (!usePhoneOTP && useEmailOTP) FormBuilderValidators.email(),
                                if (!useEmailOTP && usePhoneOTP) FormBuilderValidators.numeric(),
                              ],
                            ),
                          ),
                        ],

                        //! password field
                        if (usePassword && !showOTPBox.value) ...[
                          fieldGap,
                          Text(tr.password, style: context.textTheme.titleSmall),
                          const SizedBox(height: 8),
                          PassField(ctrl: passCtrl, name: 'password'),
                        ],

                        //! OTP box
                        if (showOTPBox.value) ...[
                          fieldGap,
                          Text(tr.otp, style: context.textTheme.titleSmall),
                          const SizedBox(height: 8),
                          FormBuilderTextField(
                            name: 'otp',
                            controller: otpCtrl,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(hintText: context.tr.enterOtp),
                          ),
                        ],
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(44, 44),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) => ForgetPassDialog(email: emailCtrl.text),
                              );
                            },
                            child: Text(
                              tr.forgetPass,
                              style: context.textTheme.bodyMedium!.copyWith(
                                decoration: TextDecoration.underline,
                                decorationColor: context.colors.primary,
                                decorationThickness: 2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        //! submit button
                        SubmitButton(
                          isLoading: loadingManual.value || !configLoaded.value,
                          onPressed: configLoaded.value
                              ? () async {
                                  hideSoftKeyboard();
                                  showOTPBox.value ? verifyOtp() : doManualLogin();
                                }
                              : null,
                          child: Text(showOTPBox.value ? context.tr.verify_otp : tr.login),
                        ),
                        const SizedBox(height: 12),

                        //! register page
                        OutlinedButton(
                          onPressed: () => RouteNames.register.goNamed(context),
                          child: Text(tr.registration),
                        ),
                      ],
                    ),
                  ),
                ),

                //! social login
                if (config.settings.googleOAuth != null || config.settings.facebookOAuth != null || Platform.isIOS) ...[
                  const OrDivider(height: 4),
                  const SizedBox(height: 12),
                  SocialLoginButtons(config),
                  // These buttons also create new accounts.
                  if (config.tncPage != null) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => showDialog<bool>(
                        context: context,
                        builder: (_) => AcceptTNCView(config.tncPage!, readOnly: true),
                      ),
                      child: Text(
                        tr.social_terms_note,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                    onPressed: () => RouteNames.home.goNamed(context),
                    child: Text(
                      tr.browseAsGuest,
                      style: context.textTheme.titleSmall!.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: context.colors.primary,
                        decorationThickness: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }
}
