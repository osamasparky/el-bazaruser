import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeina/feature/user_dash/provider/user_dash_provider.dart';
import 'package:zeina/main.export.dart';

/// "Your details" at checkout for a signed-in customer: name, email and phone,
/// filled from the account. Sent as contact_name / contact_email / contact_phone.
class ContactCard extends ConsumerWidget {
  const ContactCard({super.key, required this.formKey});

  final GlobalKey<FormBuilderState> formKey;

  /// Reads the card. Null when a field is not valid.
  static Map<String, String>? read(GlobalKey<FormBuilderState> formKey) {
    final state = formKey.currentState;
    if (state == null || !state.saveAndValidate(autoScrollWhenFocusOnInvalid: true)) return null;
    String v(String k) => '${state.value[k] ?? ''}'.trim();
    return {'contact_name': v('contact_name'), 'contact_email': v('contact_email'), 'contact_phone': v('contact_phone')};
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.tr;
    final user = ref.watch(userDashProvider.select((v) => v?.user));

    return Container(
      decoration: BoxDecoration(
        borderRadius: defaultRadius,
        color: context.colors.surfaceContainerLow,
      ),
      padding: defaultPaddingAll,
      child: FormBuilder(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.yourDetails, style: context.textTheme.titleLarge),
            const Gap(4),
            Text(
              tr.fromYourAccountNote,
              style: context.textTheme.bodySmall?.copyWith(color: context.colors.outline),
            ),
            const Gap(15),
            KTextField(
              name: 'contact_name',
              initialValue: user?.name,
              title: tr.fullName,
              hinText: tr.fullName,
              keyboardType: TextInputType.name,
              autofillHints: AutoFillHintList.firstName,
              textInputAction: TextInputAction.next,
              validator: FormBuilderValidators.required(),
            ),
            const Gap(15),
            KTextField(
              name: 'contact_email',
              initialValue: user?.email,
              title: tr.email,
              hinText: tr.email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: AutoFillHintList.email,
              textInputAction: TextInputAction.next,
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(),
                FormBuilderValidators.email(),
              ]),
            ),
            const Gap(15),
            KTextField(
              name: 'contact_phone',
              initialValue: user?.phone,
              title: tr.phone,
              hinText: '01XXXXXXXXX',
              keyboardType: TextInputType.phone,
              autofillHints: AutoFillHintList.phone,
              textInputAction: TextInputAction.done,
              validator: FormBuilderValidators.required(),
            ),
          ],
        ),
      ),
    );
  }
}
