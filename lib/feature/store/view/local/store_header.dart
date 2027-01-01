import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeina/feature/auth/controller/auth_ctrl.dart';
import 'package:zeina/feature/settings/provider/settings_provider.dart';
import 'package:zeina/feature/user_dash/provider/user_dash_provider.dart';
import 'package:zeina/main.export.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/themes/eb_tokens.dart';

import 'store_links_kit.dart';
import 'store_sheets.dart';

/// U-Store: cover, name, the ways to reach the seller, and the code of their links.
class StoreHeader extends ConsumerWidget {
  const StoreHeader({super.key, required this.store, required this.onFollowTap});

  final StoreModel store;
  final VoidCallback onFollowTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.tr;
    final userID = ref.watch(userDashProvider.select((value) => value?.user.id));
    final isFollowing = store.followers.contains(userID);
    final isLoggedIn = ref.watch(authCtrlProvider);
    final chatMode = ref.watch(settingsProvider.select((s) => s?.settings.sellerChatMode)) ?? 'app';
    final whatsapp = [for (final n in store.numbers) if (n.whatsappUrl != null) n];
    final calls = [for (final n in store.numbers) if (n.callUrl != null) n];

    final buttons = [
      if (whatsapp.isNotEmpty)
        EbButton(
          tr.links_whatsapp,
          icon: 'whatsapp',
          onTap: () => whatsapp.length == 1
              ? openOutside(whatsapp.first.whatsappUrl!)
              : showContactSheet(context, store),
        ),
      if (calls.isNotEmpty)
        EbButton(
          tr.links_call,
          icon: 'call',
          kind: EbButtonKind.outline,
          onTap: () => calls.length == 1 ? openOutside(calls.first.callUrl!) : showContactSheet(context, store),
        ),
    ];
    final quietButtons = [
      if (isLoggedIn)
        EbButton(
          isFollowing ? tr.unfollow : tr.follow,
          icon: isFollowing ? 'check' : 'plus',
          kind: EbButtonKind.quiet,
          small: true,
          onTap: onFollowTap,
        ),
      if (chatMode == 'app')
        EbButton(
          tr.links_message,
          icon: 'chat',
          kind: EbButtonKind.quiet,
          small: true,
          onTap: () => RouteNames.sellerChatDetails.pushNamed(context, pathParams: {'id': '${store.storeId}'}),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: context.onMobile ? 136 : 220,
                width: double.infinity,
                child: HostedImage(store.storeBanner, fit: BoxFit.cover),
              ),
            ),
            Positioned(
              bottom: -34,
              child: Container(
                width: 84,
                height: 84,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: context.colors.surface, shape: BoxShape.circle),
                child: ClipOval(
                  child: ColoredBox(color: EbColors.pinkTint, child: HostedImage(store.storeLogo, fit: BoxFit.cover)),
                ),
              ),
            ),
          ],
        ),
        const Gap(46),
        StoreName(store, color: context.colors.onSurface),
        const Gap(2),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            if (store.rating > 0) KRatingBar(rating: store.rating.toDouble(), itemSize: 16),
            Text(
              '${tr.products_count(store.totalProducts)} · ${store.followers.length} ${tr.followers}',
              style: ebText(13, 20, FontWeight.w400, context.colors.onSurfaceVariant),
            ),
          ],
        ),
        if (store.shortDetails.isNotEmpty) ...[
          const Gap(4),
          Text(
            store.shortDetails,
            textAlign: TextAlign.center,
            style: ebText(14, 22, FontWeight.w400, context.colors.onSurface),
          ),
        ],
        for (final row in [buttons, quietButtons])
          if (row.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: row == buttons ? 16 : 10),
              child: Row(spacing: 10, children: [for (final button in row) Expanded(child: button)]),
            ),
        if (store.publicUrl != null && store.links.isNotEmpty) ...[const Gap(16), _CodeCard(store)],
      ],
    );
  }
}

/// The store name, with the check when El-Bazar verified the seller.
class StoreName extends StatelessWidget {
  const StoreName(this.store, {super.key, this.size = 19, this.color = EbColors.ink, this.centered = true});

  final StoreModel store;
  final double size;
  final Color color;
  final bool centered;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: centered ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Flexible(child: Text(store.name, style: ebText(size, size + 12, FontWeight.w700, color))),
          if (store.isVerified) ...[
            const Gap(8),
            Semantics(
              label: context.tr.links_verified,
              child: Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: EbColors.cyan, shape: BoxShape.circle),
                child: const StoreIcon('check', size: 13, stroke: 3.2),
              ),
            ),
          ],
        ],
      );
}

class _CodeCard extends StatelessWidget {
  const _CodeCard(this.store);

  final StoreModel store;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final names = {for (final link in store.links) link.name}.toList();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: EbColors.ivory, borderRadius: BorderRadius.circular(24)),
      child: Column(
        spacing: 14,
        children: [
          Row(
            children: [
              Semantics(
                button: true,
                child: Material(
                  color: EbColors.ground,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => showCodeSheet(context, store),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: StoreQr(store.publicUrl!, size: 104, label: tr.links_bigger_code),
                    ),
                  ),
                ),
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr.links_card_title, style: ebText(17, 28, FontWeight.w700)),
                    Text(
                      names.length < 2
                          ? names.join()
                          : tr.links_names(names.sublist(0, names.length - 1).join('، '), names.last),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: ebText(14, 22, FontWeight.w400, EbColors.inkSoft),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: EbButton(
                  tr.links_open,
                  icon: 'link',
                  small: true,
                  onTap: () => RouteNames.storeLinks.pushNamed(context, pathParams: {'id': '${store.storeId}'}),
                ),
              ),
              Expanded(
                child: EbButton(
                  tr.links_share,
                  icon: 'share',
                  kind: EbButtonKind.outline,
                  small: true,
                  onTap: () => showCodeSheet(context, store),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// WhatsApp, the phone, the mail app or the browser. Web addresses come from
/// the server already checked; nothing else is opened.
Future<void> openOutside(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !const {'https', 'http', 'tel', 'mailto'}.contains(uri.scheme)) return;
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (e) {
    Logger(e, 'store links');
  }
  Toaster.showError(TR.current.links_cannot_open);
}
