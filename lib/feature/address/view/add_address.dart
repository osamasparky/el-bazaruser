import 'package:collection/collection.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/address/controller/address_ctrl.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/models/user/billing_address.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'delivery_area_fields.dart';
import 'map_view.dart';

class AddAddressView extends HookConsumerWidget {
  const AddAddressView({this.address, super.key});

  final BillingAddress? address;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billAddress = ref.watch(addressCtrlProvider(address));
    final billAddressCtrl = useCallback(() => ref.read(addressCtrlProvider(address).notifier));

    final countries = ref.watch(settingsProvider.select((v) => v?.countries ?? []));
    final hasArea = DeliveryAreaFields.hasDeliveryArea(ref);

    final formKey = useMemoized(GlobalKey<FormBuilderState>.new);

    final isLoading = useState(false);

    onAddressSubmit() async {
      final state = formKey.currentState;

      final isValid = state!.saveAndValidate(autoScrollWhenFocusOnInvalid: true);

      final data = state.value;
      if (data['longitude'] == null || data['latitude'] == null) {
        Toaster.showError(context.tr.msgSelectOnMap);
        return;
      }
      if (isValid) {
        isLoading.value = true;

        final saved = await billAddressCtrl().submitAddress(data);

        if (!context.mounted) return;
        isLoading.value = false;
        // Stay on the form when the server refuses, so nothing typed is lost.
        if (saved) context.pop();
      }
    }

    final tr = context.tr;

    return Scaffold(
      appBar: KAppBar(
        leading: SquareButton.backButton(
          onPressed: () => context.pop(),
        ),
        title: address == null ? Text(tr.create_billing) : Text(tr.edit_address),
      ),
      body: SingleChildScrollView(
        physics: defaultScrollPhysics,
        padding: defaultPaddingAll,
        child: FormBuilder(
          key: formKey,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: defaultRadius,
                  color: context.colors.surface,
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 6,
                      color: context.colors.primaryContainer.withOpacity(context.isDark ? 0.3 : 0.1),
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                padding: defaultPaddingAll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr.address_name),
                    const Gap(10),
                    FormBuilderTextField(
                      name: 'address_name',
                      initialValue: billAddress.addressName,
                      validator: FormBuilderValidators.required(),
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: context.tr.egHomeOffice,
                      ),
                    )
                  ],
                ),
              ),
              const Gap(20),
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
                      initialValue: billAddress.address,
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
                    const Gap(5),
                    Row(
                      children: [
                        const Icon(Icons.my_location_rounded, size: 20),
                        const Gap(10),
                        Flexible(
                          child: FormBuilderField<String>(
                            name: 'latitude',
                            initialValue: billAddress.lat,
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
                          height: 15,
                          width: 1,
                          color: context.colors.primary,
                          margin: defaultPadding,
                        ),
                        Flexible(
                          child: FormBuilderField<String>(
                            name: 'longitude',
                            initialValue: billAddress.lng,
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
                    const Gap(15),
                    if (hasArea)
                      DeliveryAreaFields(initialCityId: billAddress.city?.id)
                    else ...[
                      FormBuilderDropdown<int>(
                        name: 'country_id',
                        initialValue: billAddress.country?.id,
                        decoration: InputDecoration(
                          hintText: context.tr.selectCountry,
                        ),
                        onChanged: (value) {
                          final state = formKey.currentState!;
                          state.patchValue({'state_id': null, 'city_id': null});
                          billAddressCtrl().setCountry(
                            countries.firstWhereOrNull((e) => e.id == value),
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
                        initialValue: billAddress.state?.id,
                        decoration: InputDecoration(
                          hintText: context.tr.selectState,
                        ),
                        onChanged: (value) {
                          final state = formKey.currentState!;
                          state.patchValue({'city_id': null});

                          billAddressCtrl().setState(
                            billAddress.country?.states.firstWhereOrNull((e) => e.id == value),
                          );
                        },
                        items: [
                          ...?billAddress.country?.states.map(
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
                        initialValue: billAddress.city?.id,
                        decoration: InputDecoration(
                          hintText: context.tr.selectCity,
                        ),
                        onChanged: (value) {
                          billAddressCtrl().setCity(
                            billAddress.state?.cities.firstWhereOrNull((e) => e.id == value),
                          );
                        },
                        items: [
                          ...?billAddress.state?.cities.map(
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
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: defaultPaddingAll,
        child: SubmitButton(
          width: context.width,
          onPressed: onAddressSubmit,
          isLoading: isLoading.value,
          child: address != null ? Text(tr.update) : Text(tr.add_address),
        ),
      ),
    );
  }
}
