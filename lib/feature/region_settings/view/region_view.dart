import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/region_settings/controller/region_ctrl.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class RegionView extends ConsumerWidget {
  const RegionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(settingsProvider);
    final region = ref.watch(regionCtrlProvider);
    final regionCtrl = ref.read(regionCtrlProvider.notifier);
    return Scaffold(
      appBar: KAppBar(
        leading: SquareButton.backButton(
          onPressed: () => context.pop(),
        ),
        title: Text(context.tr.currency),
      ),
      body: config == null
          ? const EmptyWidget.onError()
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                physics: defaultScrollPhysics,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr.currency,
                      style: context.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    ...config.currency.map(
                      (currency) => RadioListTile(
                        groupValue: region.currency?.uid,
                        value: currency.uid,
                        onChanged: (value) {
                          regionCtrl.setCurrencyCode(currency, resetState: true);
                        },
                        secondary: Text.rich(
                          TextSpan(
                            text: currency.name,
                            style: context.textTheme.bodyLarge!.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            children: [
                              TextSpan(
                                text: ' (${currency.symbol})',
                                style: context.textTheme.bodyMedium!.copyWith(
                                  fontWeight: FontWeight.w300,
                                ),
                              )
                            ],
                          ),
                        ),
                        controlAffinity: ListTileControlAffinity.trailing,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
