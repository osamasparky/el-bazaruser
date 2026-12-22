import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/on_board/controller/onboard_ctrl.dart';
import 'package:zeina/feature/settings/controller/settings_ctrl.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/widgets/app_image.dart';
import 'package:zeina/widgets/error_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// U-Onboard1..3: a large photo with rounded bottom corners, the title and
/// text of each page from the settings, dots, a full-width next button and a
/// skip link. Skip, or next on the last page, turns onboarding off and opens
/// home, as before.
class OnBoardPage extends HookConsumerWidget {
  const OnBoardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsCtrl = ref.watch(settingsCtrlProvider);
    final controller = usePageController();
    final page = useState(0);

    Future<void> finish() async {
      await ref.read(onboardCtrlProvider.notifier).disableOnBoard();
      if (context.mounted) RouteNames.home.goNamed(context);
    }

    return settingsCtrl.when(
      error: (e, s) => Scaffold(
        body: ErrorView.reload(e, s, () => ref.refresh(settingsCtrlProvider)),
      ),
      loading: () => const SplashView(),
      data: (config) {
        final pages = config.settings.onBoarding;
        if (pages.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) => finish());
          return const SplashView();
        }
        final isLast = page.value >= pages.length - 1;

        return Scaffold(
          body: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: controller,
                  itemCount: pages.length,
                  onPageChanged: (i) => page.value = i,
                  itemBuilder: (context, i) {
                    final item = pages[i];
                    return Column(
                      children: [
                        Expanded(
                          flex: 11,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                            child: HostedImage(
                              item.image,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 5,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                            child: Column(
                              children: [
                                Text(
                                  item.heading,
                                  textAlign: TextAlign.center,
                                  style: context.textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  item.description,
                                  textAlign: TextAlign.center,
                                  style: context.textTheme.bodyLarge!.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == page.value ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == page.value ? context.colors.primary : context.colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (isLast) {
                        finish();
                      } else {
                        controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                      }
                    },
                    child: Text(isLast ? context.tr.getStarted : context.tr.next),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextButton(
                    onPressed: finish,
                    style: TextButton.styleFrom(minimumSize: const Size(88, 44)),
                    child: Text(
                      context.tr.skip,
                      style: context.textTheme.titleSmall!.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: context.colors.primary,
                        decorationThickness: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
