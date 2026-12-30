import 'package:collection/collection.dart';
import 'package:zeina/feature/address/view/delivery_area_fields.dart';
import 'package:zeina/feature/address/view/map_view.dart';
import 'package:zeina/feature/check_out/controller/checkout_ctrl.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/main.export.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

class BillingAddressFields extends HookConsumerWidget {
  const BillingAddressFields({super.key, required this.formKey});
  final GlobalKey<FormBuilderState> formKey;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.tr;
    final checkout = ref.watch(checkoutCtrlProvider);
    final checkoutCtrl = useCallback(() => ref.read(checkoutCtrlProvider.notifier));
    final countries = ref.watch(settingsProvider.select((v) => v?.countries ?? []));
    final hasArea = DeliveryAreaFields.hasDeliveryArea(ref);

    // Fixed delivery area: keep Egypt / the governorate / the default city on the
    // order so shipping and the order body have them without asking.
    useEffect(() {
      if (!hasArea) return null;
      final config = ref.read(settingsProvider);
      Future.microtask(
        () => checkoutCtrl().copyWithAddress(
          country: () => config?.areaCountry,
          cState: () => config?.areaState,
          city: () => checkout.billingAddress?.city ?? config?.areaDefaultCity,
        ),
      );
      return null;
    }, [hasArea]);

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: defaultRadius,
            color: context.colors.surface,
            boxShadow: [
              BoxShadow(
                blurRadius: 6,
                color: context.colors.primaryContainer.withOpacity(
                  context.isDark ? 0.3 : 0.1,
                ),
                offset: const Offset(0, 0),
              ),
            ],
          ),
          padding: defaultPaddingAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr.basic_info,
                style: context.textTheme.titleLarge,
              ),
              const SizedBox(height: 15),
              KTextField(
                name: 'first_name',
                keyboardType: TextInputType.name,
                autofillHints: AutoFillHintList.firstName,
                textInputAction: TextInputAction.next,
                validator: FormBuilderValidators.required(),
                hinText: tr.fullName,
                title: tr.fullName,
              ),
              const SizedBox(height: 15),
              KTextField(
                name: 'phone',
                title: tr.phone,
                hinText: '01XXXXXXXXX',
                keyboardType: TextInputType.phone,
                autofillHints: AutoFillHintList.phone,
                textInputAction: TextInputAction.next,
                validator: FormBuilderValidators.compose(
                  [
                    FormBuilderValidators.required(),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              KTextField(
                name: 'email',
                title: tr.email,
                hinText: tr.email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: AutoFillHintList.email,
                textInputAction: TextInputAction.next,
                validator: FormBuilderValidators.compose(
                  [
                    FormBuilderValidators.required(),
                    FormBuilderValidators.email(),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Container(
          decoration: BoxDecoration(
            borderRadius: defaultRadius,
            color: context.colors.surface,
            boxShadow: [
              BoxShadow(
                blurRadius: 6,
                color: context.colors.primaryContainer.withOpacity(context.isDark ? 0.3 : 0.06),
                offset: const Offset(0, 0),
              ),
            ],
          ),
          padding: defaultPaddingAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KTextField(
                name: 'address',
                textInputAction: TextInputAction.next,
                autofillHints: AutoFillHintList.address,
                keyboardType: TextInputType.streetAddress,
                title: tr.addressDetails,
                hinText: tr.addressDetailsHint,
                validator: FormBuilderValidators.required(),
                suffix: IconButton(
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(63),
                    backgroundColor: context.colors.primary.withOpacity(.1),
                    foregroundColor: context.colors.primary,
                    shape: const RoundedRectangleBorder(
                      borderRadius: Corners.medBorder,
                    ),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => AddressMapView(
                        onLocationSelect: (latLng, address, code) {
                          final state = formKey.currentState!;
                          state.patchValue({
                            if (address?.isNotEmpty ?? false) 'address': address,
                            if (latLng != null) ...{
                              'latitude': '${latLng.latitude}',
                              'longitude': '${latLng.longitude}',
                            },
                            if (code != null && !hasArea) ...{
                              'country_id': countries.firstWhereOrNull((e) => e.code == code)?.id,
                            },
                          });
                        },
                      ),
                    );
                  },
                  icon: const Icon(Icons.location_on_rounded),
                ),
              ),
              // const Gap(5),
              Opacity(
                opacity: 0,
                child: Row(
                  children: [
                    const Gap(10),
                    Flexible(
                      child: FormBuilderField<String>(
                        name: 'latitude',
                        builder: (state) => Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: '${TR.current.latitude}: '),
                              TextSpan(text: double.tryParse(state.value ?? '')?.toStringAsFixed(4) ?? '--'),
                            ],
                          ),
                          style: context.textTheme.bodySmall,
                          maxLines: 1,
                        ),
                      ),
                    ),
                    DecoratedContainer(
                      height: 10,
                      width: 1,
                      color: context.colors.primary,
                      margin: defaultPadding,
                    ),
                    Flexible(
                      child: FormBuilderField<String>(
                        name: 'longitude',
                        builder: (state) => Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: '${TR.current.longitude}: '),
                              TextSpan(text: double.tryParse(state.value ?? '')?.toStringAsFixed(4) ?? '--'),
                            ],
                          ),
                          style: context.textTheme.bodySmall,
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(15),
              if (hasArea)
                DeliveryAreaFields(
                  initialCityId: checkout.billingAddress?.city?.id,
                  onCityChanged: (city) => checkoutCtrl().copyWithAddress(city: () => city),
                )
              else ...[
                FormBuilderDropdown<int>(
                  name: 'country_id',
                  decoration: InputDecoration(
                    hintText: tr.selectCountry,
                  ),
                  onChanged: (value) {
                    final state = formKey.currentState!;
                    state.patchValue({'state_id': null, 'city_id': null});
                    checkoutCtrl().copyWithAddress(
                      country: () => countries.firstWhereOrNull((e) => e.id == value),
                    );
                  },
                  items: [
                    ...countries.map(
                      (e) => DropdownMenuItem(
                        value: e.id,
                        child: Text(e.name),
                      ),
                    ),
                  ],
                  validator: FormBuilderValidators.required(),
                ),
                const Gap(15),
                FormBuilderDropdown<int>(
                  name: 'state_id',
                  decoration: InputDecoration(
                    hintText: tr.selectState,
                  ),
                  onChanged: (value) {
                    final state = formKey.currentState!;
                    state.patchValue({'city_id': null});

                    checkoutCtrl().copyWithAddress(
                      cState: () => checkout.billingAddress?.country?.states.firstWhereOrNull((e) => e.id == value),
                    );
                  },
                  items: [
                    ...?checkout.billingAddress?.country?.states.map(
                      (e) => DropdownMenuItem(
                        value: e.id,
                        child: Text(e.name),
                      ),
                    ),
                  ],
                  validator: FormBuilderValidators.required(),
                ),
                const Gap(15),
                FormBuilderDropdown<int>(
                  name: 'city_id',
                  decoration: InputDecoration(
                    hintText: tr.selectCity,
                  ),
                  onChanged: (value) {
                    checkoutCtrl().copyWithAddress(
                      city: () => checkout.billingAddress?.state?.cities.firstWhereOrNull((e) => e.id == value),
                    );
                  },
                  items: [
                    ...?checkout.billingAddress?.state?.cities.map(
                      (e) => DropdownMenuItem(
                        value: e.id,
                        child: Text(e.name),
                      ),
                    ),
                  ],
                  validator: FormBuilderValidators.required(),
                ),
              ],
              const Gap(15),
            ],
          ),
        ),
      ],
    );
  }
}
