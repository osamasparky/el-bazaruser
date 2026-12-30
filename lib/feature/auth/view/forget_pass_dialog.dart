import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/auth/view/registration_page.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ForgetPassDialog extends HookConsumerWidget {
  const ForgetPassDialog({
    super.key,
    required this.email,
  });

  final String email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authCtrl = useCallback(() => ref.read(authCtrlProvider.notifier));
    final formKey = useMemoized(GlobalKey<FormBuilderState>.new);

    final emailCtrl = useTextEditingController();
    final otpCtrl = useTextEditingController();
    final passwordCtrl = useTextEditingController();
    final confirmPassCtrl = useTextEditingController();

    final isLoading = useState(false);
    final showPassBoxes = useState(false);
    final showOTPBox = useState(false);

    final isWorking = showOTPBox.value || showPassBoxes.value;

    void toggleLoading(bool v) => isLoading.value = v;
    final tr = context.tr;
    useEffect(() {
      emailCtrl.text = email;
      return null;
    }, const []);

    String getButtonText() {
      if (showOTPBox.value) {
        return tr.verify_otp;
      }
      if (showPassBoxes.value) {
        return tr.resetPass;
      }
      return tr.sendOTP;
    }

    // U-Forgot, U-Code, U-NewPass: the same three steps as before, shown as
    // a full page with the design's title and text for each step.
    final String title;
    final String subtitle;
    if (showOTPBox.value) {
      title = tr.codeTitle;
      subtitle = tr.codeSentTo(emailCtrl.text);
    } else if (showPassBoxes.value) {
      title = tr.newPassTitle;
      subtitle = tr.newPassHint;
    } else {
      title = tr.forgetPass;
      subtitle = tr.forgotHint;
    }

    Future<void> close() async {
      if (!isWorking) return context.nPop();

      final result = await showDialog(
        context: context,
        builder: (context) => const _Cancellation(),
      );
      if (context.mounted && result == true) context.nPop();
    }

    return Dialog.fullscreen(
      child: Scaffold(
        appBar: KAppBar(
          leading: SquareButton.backButton(onPressed: close),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: context.onMobile ? 16 : context.width / 5, vertical: 8),
          child: FormBuilder(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: context.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: context.textTheme.bodyMedium!.copyWith(color: context.colors.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                if (!showOTPBox.value && !showPassBoxes.value) ...[
                  Text(tr.email, style: context.textTheme.titleSmall),
                  const SizedBox(height: 8),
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
                        FormBuilderValidators.required(),
                        FormBuilderValidators.email(),
                      ],
                    ),
                  ),
                ],
                if (showOTPBox.value) ...[
                  FormBuilderTextField(
                    name: 'otp',
                    controller: otpCtrl,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: context.textTheme.headlineSmall!.copyWith(letterSpacing: 0),
                    decoration: InputDecoration(hintText: context.tr.enterOtp),
                  ),
                ],
                if (showPassBoxes.value) ...[
                  Text(tr.newPassTitle, style: context.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  PassField(name: 'password', ctrl: passwordCtrl),
                  const SizedBox(height: 16),
                  Text(tr.confirm_password, style: context.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  PassField(name: 'password_confirmation', ctrl: confirmPassCtrl, matchCtrl: passwordCtrl),
                ],
                const SizedBox(height: 24),
                SubmitButton(
                  isLoading: isLoading.value,
                  onPressed: () async {
                    final state = formKey.currentState;
                    final isValid = state?.saveAndValidate() ?? false;
                    if (showOTPBox.value) {
                      if (!isValid) return;
                      toggleLoading(true);

                      final isOtpOk = await authCtrl().passwordResetVerification(emailCtrl.text, otpCtrl.text);
                      if (isOtpOk) {
                        showPassBoxes.value = true;
                        showOTPBox.value = false;
                      }
                    } else if (showPassBoxes.value) {
                      if (!isValid) return;
                      toggleLoading(true);

                      final didSucceed = await authCtrl().resetPassword(
                        emailCtrl.text,
                        otpCtrl.text,
                        passwordCtrl.text,
                        confirmPassCtrl.text,
                      );

                      if (context.mounted && didSucceed) {
                        toggleLoading(false);
                        context.nPop();
                      }
                    } else {
                      if (!isValid) return;
                      toggleLoading(true);

                      final didOtpSent = await authCtrl().forgetPassword(emailCtrl.text);
                      if (didOtpSent) showOTPBox.value = true;
                    }
                    toggleLoading(false);
                  },
                  child: Text(getButtonText()),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(minimumSize: const Size(88, 44)),
                    onPressed: close,
                    child: Text(tr.cancel),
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

class _Cancellation extends StatelessWidget {
  const _Cancellation();

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    return AlertDialog(
      title: Text(tr.are_you_sure),
      insetPadding: const EdgeInsets.all(15),
      content: Text(tr.confirmCancel),
      actions: [
        TextButton(
          onPressed: () => context.nPop(),
          child: Text(tr.no),
        ),
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: context.colors.error.withValues(alpha: .1),
          ),
          onPressed: () => context.nPop(true),
          child: Text(tr.yes),
        ),
      ],
    );
  }
}
