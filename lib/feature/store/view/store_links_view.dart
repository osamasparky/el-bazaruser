import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeina/feature/store/controller/shop_ctrl.dart';
import 'package:zeina/main.export.dart';
import 'package:zeina/themes/eb_tokens.dart';

import 'local/store_header.dart';
import 'local/store_links_kit.dart';
import 'local/store_sheets.dart';

/// U-ShopLinks: all the seller's links. They open outside the app.
class StoreLinksView extends ConsumerWidget {
  const StoreLinksView(this.storeId, {super.key});

  final String storeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.tr;
    final details = ref.watch(storeDetailsCtrlProvider(storeId));
    final store = details.valueOrNull?.store;

    Iterable<StoreLink> only(Set<String> platforms) =>
        store?.links.where((link) => platforms.contains(link.platform)) ?? const [];

    return Scaffold(
      appBar: KAppBar(
        leading: SquareButton.backButton(onPressed: () => context.pop()),
        title: Text(tr.links_page_title),
        actions: [
          if (store?.publicUrl != null)
            IconButton(
              tooltip: tr.links_share,
              onPressed: () => showCodeSheet(context, store!),
              icon: StoreIcon('share', color: context.colors.onSurface),
            ),
        ],
      ),
      body: details.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => ErrorView.reload(e, s, () => ref.refresh(storeDetailsCtrlProvider(storeId))),
        data: (data) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: EbColors.ivory, borderRadius: BorderRadius.circular(22)),
              child: Row(
                children: [
                  ClipOval(
                    child: SizedBox.square(
                      dimension: 64,
                      child: ColoredBox(
                        color: EbColors.pink,
                        child: HostedImage(data.store.storeLogo, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  const Gap(16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StoreName(data.store, size: 16, centered: false),
                        if (data.store.shortDetails.isNotEmpty)
                          Text(
                            data.store.shortDetails,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: ebText(14, 22, FontWeight.w400, EbColors.inkSoft),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (data.store.links.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(tr.links_none, textAlign: TextAlign.center, style: context.textTheme.bodyLarge),
              ),
            for (final (title, links) in [
              (tr.links_social, only(const {'tiktok', 'facebook', 'instagram', 'x', 'youtube'})),
              (tr.links_google_email, only(const {'google', 'email'})),
              (tr.links_sites, only(const {'website'})),
            ])
              if (links.isNotEmpty) ...[
                const Gap(12),
                Text(title, style: ebText(19, 32, FontWeight.w700, context.colors.onSurface)),
                for (final link in links)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: StoreLinkRow(
                      platform: link.platform,
                      name: link.name,
                      handle: link.handle,
                      onTap: () => openOutside(link.url),
                    ),
                  ),
              ],
          ],
        ),
      ),
    );
  }
}
