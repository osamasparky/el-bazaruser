import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/auth/view/social_login_buttons.dart';
import 'package:zeina/feature/auth/view/tnc_accept_view.dart';
import 'package:zeina/feature/settings/controller/settings_ctrl.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class RegistrationPage extends HookConsumerWidget {
  const RegistrationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authCtrl = useCallback(() => ref.read(authCtrlProvider.notifier));
    final config = ref.watch(settingsProvider);

    final scrollCtrl = useScrollController();
    final nameCtrl = useTextEditingController();
    final emailCtrl = useTextEditingController();
    final phoneCtrl = useTextEditingController();
    final passCtrl = useTextEditingController();
    final confirmPassCtrl = useTextEditingController();
    final otpCtrl = useTextEditingController();
    final isLoading = useState(false);

    final formKey = useMemoized(GlobalKey<FormBuilderState>.new);
    final showOTPBox = useState(false);
    if (config == null) {
      return ErrorView.reload(
        TR.current.something_went_wrong,
        () => ref.read(settingsCtrlProvider.notifier).reload(),
        null,
      );
    }

    final tncPage = config.tncPage;

    final useEmailOTP = config.settings.emailOTP;
    final usePhoneOTP = config.settings.phoneOTP;

    bool validateField() {
      final isValid = formKey.currentState?.saveAndValidate() ?? false;
      return isValid;
    }

    Future<void> startSigningUp() async {
      if (!validateField()) return;

      isLoading.value = true;
      final value = await authCtrl().signUp(
        name: nameCtrl.text,
        email: emailCtrl.text,
        phone: phoneCtrl.text,
        pass: passCtrl.text,
        confirmPass: confirmPassCtrl.text,
      );
      if (!context.mounted) return;
      isLoading.value = false;
      showOTPBox.value = value;
      await scrollCtrl.animateTo(
        0,
        duration: Times.fastest,
        curve: Curves.easeIn,
      );
    }

    Future<void> verifyOtp() async {
      if (!validateField()) return;

      isLoading.value = true;
      final verified = await authCtrl().verifyOTP(
        otpCtrl.text,
        identifier: emailCtrl.text.trim().isNotEmpty ? emailCtrl.text : phoneCtrl.text,
      );
      if (!context.mounted) return;
      showOTPBox.value = !verified;
      isLoading.value = false;
      otpCtrl.clear();
    }

    final tr = context.tr;
    const gap = SizedBox(height: 16);
    const labelGap = SizedBox(height: 8);

    // U-Signup: a plain top bar with back and title, stacked fields, the
    // terms check, a pill submit button, social pills and the login link.
    return Scaffold(
      appBar: KAppBar(
        leading: SquareButton.backButton(
          onPressed: () => context.pop(),
        ),
        title: Text(tr.registration, style: context.textTheme.titleLarge),
      ),
      body: SingleChildScrollView(
        controller: scrollCtrl,
        padding: EdgeInsets.symmetric(
          horizontal: context.onMobile ? 16 : context.width / 5,
          vertical: 16,
        ),
        child: FormBuilder(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!showOTPBox.value) ...[
                //! Name field
                Text(tr.full_name, style: context.textTheme.titleSmall),
                labelGap,
                FormBuilderTextField(
                  name: 'name',
                  controller: nameCtrl,
                  autofillHints: AutoFillHintList.name,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(hintText: tr.enter_name),
                  validator: FormBuilderValidators.required(),
                ),
                gap,

                //! Email field
                Text(tr.email, style: context.textTheme.titleSmall),
                labelGap,
                FormBuilderTextField(
                  name: 'email',
                  controller: emailCtrl,
                  autofillHints: AutoFillHintList.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(hintText: 'name@example.com'),
                  validator: FormBuilderValidators.compose(
                    [
                      if ((!useEmailOTP && !usePhoneOTP) || useEmailOTP) FormBuilderValidators.required(),
                      FormBuilderValidators.email(),
                    ],
                  ),
                ),
                gap,

                //! Phone field
                Text(tr.phone, style: context.textTheme.titleSmall),
                labelGap,
                FormBuilderTextField(
                  name: 'phone',
                  controller: phoneCtrl,
                  autofillHints: AutoFillHintList.phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(hintText: '01x xxxx xxxx'),
                  validator: FormBuilderValidators.compose(
                    [
                      if (usePhoneOTP) FormBuilderValidators.required(),
                      FormBuilderValidators.numeric(),
                    ],
                  ),
                ),
                gap,

                //! Password field
                Text(tr.password, style: context.textTheme.titleSmall),
                labelGap,
                PassField(name: 'password', ctrl: passCtrl),
                gap,

                //! Confirm password field
                Text(tr.confirm_password, style: context.textTheme.titleSmall),
                labelGap,
                PassField(name: 'confirm_password', ctrl: confirmPassCtrl, matchCtrl: passCtrl),
              ],

              //! OTP box
              if (showOTPBox.value) ...[
                Text(tr.otp, style: context.textTheme.titleSmall),
                labelGap,
                FormBuilderTextField(
                  name: 'otp',
                  controller: otpCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(hintText: context.tr.enterOtp),
                  validator: FormBuilderValidators.required(),
                ),
              ],

              //! TNC
              if (tncPage != null && !showOTPBox.value) TNCCheckWidget(tncPage) else const SizedBox(height: 20),

              //! Submit Button
              SubmitButton(
                isLoading: isLoading.value,
                onPressed: () async {
                  hideSoftKeyboard();
                  showOTPBox.value ? verifyOtp() : startSigningUp();
                },
                child: Text(showOTPBox.value ? tr.verify_otp : tr.create_account),
              ),

              //! social login
              if (config.settings.googleOAuth != null || config.settings.facebookOAuth != null) ...[
                const SizedBox(height: 12),
                const OrDivider(height: 4),
                const SizedBox(height: 12),
                SocialLoginButtons(config),
              ],

              //! to login page
              const SizedBox(height: 20),
              Center(
                child: Text.rich(
                  TextSpan(
                    text: '${tr.already_have_account} ',
                    style: context.textTheme.bodyMedium,
                    children: [
                      TextSpan(
                        text: tr.login_now,
                        style: context.textTheme.titleSmall!.copyWith(
                          decoration: TextDecoration.underline,
                          decorationColor: context.colors.primary,
                          decorationThickness: 2,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () => RouteNames.login.goNamed(context),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class PassField extends HookConsumerWidget {
  const PassField({
    super.key,
    this.ctrl,
    required this.name,
    this.matchCtrl,
  });
  final String name;
  final TextEditingController? ctrl;

  /// The first password field, when this one repeats it.
  final TextEditingController? matchCtrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidePass = useState(false);
    final tr = context.tr;
    return FormBuilderTextField(
      name: name,
      controller: ctrl,
      autofillHints: AutoFillHintList.password,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.next,
      obscureText: !hidePass.value,
      decoration: InputDecoration(
        hintText: '*' * 8,
        suffixIcon: IconButton(
          focusNode: FocusNode(skipTraversal: true),
          onPressed: () {
            hidePass.value = !hidePass.value;
          },
          icon: hidePass.value ? const Icon(Icons.visibility_rounded) : const Icon(Icons.visibility_off_rounded),
        ),
      ),
      validator: FormBuilderValidators.compose(
        [
          FormBuilderValidators.required(),
          FormBuilderValidators.minLength(6),
          if (matchCtrl != null)
            (v) {
              if (v != matchCtrl!.text) return tr.pass_not_match;
              return null;
            }
        ],
      ),
    );
  }
}
