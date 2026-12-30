import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/settings/controller/settings_ctrl.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsCtrlProvider);
    final settingsCtrl = ref.read(settingsCtrlProvider.notifier);
    return Scaffold(
      appBar: KAppBar(
        title: Text(context.tr.settings),
        leading: SquareButton.backButton(
          onPressed: () => context.pop(),
        ),
      ),
      body: settings.when(
        error: (e, s) => ErrorView.reload(e, s, () => settingsCtrl.reload()),
        loading: () => Loader.list(),
        data: (config) {
          return settings.isLoading
              ? const Loader()
              : RefreshIndicator(
                  onRefresh: () => ref.read(settingsCtrlProvider.notifier).reload(),
                  child: ListView(
                    physics: defaultScrollPhysics,
                    children: [
                      // Nothing to choose while the site has one currency.
                      if (config.currency.length > 1)
                        ListTile(
                          onTap: () => RouteNames.region.goNamed(context),
                          leading: const Icon(Icons.payments_outlined),
                          title: Text(context.tr.currency),
                        ),
                      if (ref.watch(authCtrlProvider))
                        ListTile(
                          onTap: () => RouteNames.blockedList.goNamed(context),
                          leading: const Icon(Icons.block_rounded),
                          title: Text(context.tr.blocked_list),
                        ),
                      ...config.extraPages.map(
                        (page) => ListTile(
                          onTap: () {
                            RouteNames.extraPage.goNamed(
                              context,
                              pathParams: {'pageId': page.uid},
                            );
                          },
                          leading: const Icon(Icons.description_outlined),
                          title: Text(page.name),
                        ),
                      )
                    ],
                  ),
                );
        },
      ),
    );
  }
}
