import 'package:collection/collection.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/main.export.dart';
import 'package:material_ui/material_ui.dart';

/// El-Bazar delivers in one governorate (the server's `delivery_area`).
/// The country and the governorate are fixed, so they go as hidden fields and
/// the customer only picks the city (Zagazig by default).
///
/// Use [hasDeliveryArea] first: without an area, show the full lists instead.
class DeliveryAreaFields extends ConsumerWidget {
  const DeliveryAreaFields({super.key, this.initialCityId, this.onCityChanged});

  final int? initialCityId;
  final void Function(StateCity? city)? onCityChanged;

  static bool hasDeliveryArea(WidgetRef ref) => ref.watch(settingsProvider.select((v) => v?.areaState != null));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final country = settings?.areaCountry;
    final state = settings?.areaState;
    if (country == null || state == null) return const SizedBox.shrink();

    final cities = settings!.areaCities;
    final initialCity = cities.firstWhereOrNull((c) => c.id == initialCityId) ?? settings.areaDefaultCity;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormBuilderField<int>(
          name: 'country_id',
          initialValue: country.id,
          builder: (_) => const SizedBox.shrink(),
        ),
        FormBuilderField<int>(
          name: 'state_id',
          initialValue: state.id,
          builder: (_) => const SizedBox.shrink(),
        ),
        Text(context.tr.city, style: context.textTheme.titleMedium),
        const Gap(8),
        FormBuilderDropdown<int>(
          name: 'city_id',
          initialValue: initialCity?.id,
          decoration: InputDecoration(hintText: context.tr.selectCity),
          onChanged: (value) => onCityChanged?.call(cities.firstWhereOrNull((c) => c.id == value)),
          items: [
            for (final city in cities) DropdownMenuItem(value: city.id, child: Text(city.name)),
          ],
          validator: FormBuilderValidators.required(),
        ),
        const Gap(6),
        Row(
          children: [
            Icon(Icons.local_shipping_outlined, size: 18, color: context.colors.outline),
            const Gap(6),
            Flexible(
              child: Text(
                context.tr.weDeliverIn(state.name),
                style: context.textTheme.bodySmall?.copyWith(color: context.colors.outline),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
