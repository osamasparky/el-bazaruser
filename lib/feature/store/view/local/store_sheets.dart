import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zeina/main.export.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/themes/eb_tokens.dart';

import 'store_header.dart';
import 'store_links_kit.dart';

Future<void> _showSheet(BuildContext context, Widget child) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      backgroundColor: EbColors.ground,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(color: const Color(0xFFDDD8D5), borderRadius: BorderRadius.circular(9)),
                ),
              ),
              const Gap(16),
              child,
            ],
          ),
        ),
      ),
    );

/// U-ShopContact: every number of the seller. Copy, message or call.
Future<void> showContactSheet(BuildContext context, StoreModel store) => _showSheet(context, _ContactSheet(store));

/// U-ShopQR: the store's code. Share, save, or open the links here.
Future<void> showCodeSheet(BuildContext context, StoreModel store) => _showSheet(context, _CodeSheet(store));

class _ContactSheet extends StatelessWidget {
  const _ContactSheet(this.store);

  final StoreModel store;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr.links_contact_title, style: ebText(19, 32, FontWeight.w700)),
        Text(store.name, style: ebText(14, 22, FontWeight.w400, EbColors.inkSoft)),
        const Gap(8),
        for (final number in store.numbers) ...[
          if (number.whatsappUrl != null)
            _row(context, number, 'whatsapp', tr.links_whatsapp, tr.links_send, EbButtonKind.main, number.whatsappUrl!),
          if (number.callUrl != null)
            _row(context, number, 'call', tr.links_call, tr.links_call_now, EbButtonKind.outline, number.callUrl!),
        ],
        const Gap(14),
        EbButton(tr.links_close, kind: EbButtonKind.quiet, onTap: () => Navigator.of(context).pop()),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    StoreNumber number,
    String icon,
    String kindName,
    String action,
    EbButtonKind kind,
    String url,
  ) =>
      Container(
        constraints: const BoxConstraints(minHeight: 68),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: EbColors.line))),
        child: Row(
          children: [
            StoreIconCircle(icon),
            const Gap(10),
            Expanded(child: StoreItemText(number.label.isEmpty ? kindName : number.label, number.display)),
            IconButton(
              tooltip: context.tr.links_copy_number,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: number.display));
                Toaster.showSuccess(TR.current.links_number_copied);
              },
              icon: const StoreIcon('copy', size: 20),
            ),
            const Gap(4),
            EbButton(action, kind: kind, small: true, onTap: () => openOutside(url)),
          ],
        ),
      );
}

class _CodeSheet extends HookWidget {
  const _CodeSheet(this.store);

  final StoreModel store;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final url = store.publicUrl!;
    final saving = useState(false);

    Future<void> save() async {
      saving.value = true;
      try {
        final Uint8List png = await storePosterPng(url: url, name: store.name, line: tr.links_scan);
        await savePosterToPhotos(png, url)
            ? Toaster.showSuccess(tr.links_picture_saved)
            : Toaster.showError(tr.links_picture_not_saved);
      } catch (e) {
        Logger(e, 'store links');
        Toaster.showError(tr.links_picture_not_saved);
      } finally {
        if (context.mounted) saving.value = false;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StoreName(store),
        Text(
          tr.links_scan_other,
          textAlign: TextAlign.center,
          style: ebText(14, 22, FontWeight.w400, EbColors.inkSoft),
        ),
        const Gap(14),
        Center(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: EbColors.ground,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: EbColors.cyan, width: 3),
            ),
            child: StoreQr(url, size: 216, label: tr.links_code),
          ),
        ),
        const Gap(14),
        StoreUrlField(url: url, copyLabel: tr.links_copy, onCopied: () => Toaster.showSuccess(tr.links_copied)),
        const Gap(14),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: Builder(
                builder: (context) => EbButton(
                  tr.links_share,
                  icon: 'share',
                  onTap: () {
                    // iPad needs the place the share window points to.
                    final box = context.findRenderObject() as RenderBox?;
                    SharePlus.instance.share(
                      ShareParams(
                        uri: Uri.parse(url),
                        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
                      ),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: EbButton(
                tr.links_save_picture,
                icon: 'download',
                kind: EbButtonKind.outline,
                loading: saving.value,
                onTap: save,
              ),
            ),
          ],
        ),
        if (store.links.isNotEmpty) ...[
          const Gap(10),
          Center(
            child: EbTextLink(
              tr.links_open_here,
              onTap: () {
                final navigator = Navigator.of(context);
                RouteNames.storeLinks.pushNamed(context, pathParams: {'id': '${store.storeId}'});
                navigator.pop();
              },
            ),
          ),
        ],
      ],
    );
  }
}
