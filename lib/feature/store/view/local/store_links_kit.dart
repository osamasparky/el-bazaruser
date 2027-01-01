import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr/qr.dart';
import 'package:zeina/themes/eb_tokens.dart';

// The same file is in UserApp and VendorApp, apart from the two imports and asset paths.

const _markAsset = 'assets/logo/qr_mark.png';
const _logoAsset = 'assets/logo/el_bazar_logo.png';

/// A number shoppers can message or call.
class StoreNumber {
  const StoreNumber({
    required this.id,
    required this.type,
    required this.label,
    required this.number,
    required this.display,
    required this.whatsappUrl,
    required this.callUrl,
    required this.isVisible,
  });

  factory StoreNumber.fromMap(Map<String, dynamic> map) => StoreNumber(
        id: int.tryParse('${map['id']}') ?? 0,
        type: '${map['type'] ?? 'call'}',
        label: '${map['label'] ?? ''}',
        number: '${map['number'] ?? ''}',
        display: '${map['display'] ?? map['number'] ?? ''}',
        whatsappUrl: map['whatsapp_url'] as String?,
        callUrl: map['call_url'] as String?,
        isVisible: map['is_visible'] != false,
      );

  /// whatsapp, call or both
  final String type;
  final int id;
  final String label;
  final String number;
  final String display;
  final String? whatsappUrl;
  final String? callUrl;
  final bool isVisible;

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'label': label,
        'number': number,
        'display': display,
        'whatsapp_url': whatsappUrl,
        'call_url': callUrl,
        'is_visible': isVisible,
      };
}

/// One of the seller's pages elsewhere, or their email.
class StoreLink {
  const StoreLink({
    required this.id,
    required this.platform,
    required this.label,
    required this.name,
    required this.handle,
    required this.address,
    required this.url,
    required this.isVisible,
  });

  factory StoreLink.fromMap(Map<String, dynamic> map) => StoreLink(
        id: int.tryParse('${map['id']}') ?? 0,
        platform: '${map['platform'] ?? 'website'}',
        label: '${map['label'] ?? ''}',
        name: '${map['name'] ?? ''}',
        handle: '${map['handle'] ?? ''}',
        address: '${map['address'] ?? ''}',
        url: '${map['url'] ?? ''}',
        isVisible: map['is_visible'] != false,
      );

  final int id;
  final String platform;
  final String label;
  final String name;
  final String handle;
  final String address;
  final String url;
  final bool isVisible;

  Map<String, dynamic> toMap() => {
        'id': id,
        'platform': platform,
        'label': label,
        'name': name,
        'handle': handle,
        'address': address,
        'url': url,
        'is_visible': isVisible,
      };
}

/// Lists from the server; an older server does not send them.
List<T> storeItems<T>(Object? list, T Function(Map<String, dynamic>) fromMap) =>
    [if (list is List) for (final item in list) if (item is Map) fromMap(Map<String, dynamic>.from(item))];

TextStyle ebText(double size, double line, [FontWeight weight = FontWeight.w400, Color color = EbColors.ink]) =>
    GoogleFonts.cairo(fontSize: size, height: line / size, fontWeight: weight, color: color, letterSpacing: 0);

/// Line icons from the design.
class StoreIcon extends StatelessWidget {
  const StoreIcon(this.name, {super.key, this.size = 22, this.color = EbColors.ink, this.stroke = 1.9});

  final String name;
  final double size;
  final Color color;
  final double stroke;

  static const _paths = {
    'whatsapp': '<path d="M4 20L5.200 16C1 8 8 3 12.500 3.500C19 4 22 11 18.500 16C16 19.500 12 20 8.500 18.700ZM9 8.500C9 12 12 15 15.500 15L16 13.300L14 12.300L13 13.200C12 12.700 11.300 12 10.800 11L11.700 10L10.700 8Z"/>',
    'call': '<path d="M5 4H9L11 9L8.500 10.500C9.500 13 11 14.500 13.500 15.500L15 13L20 15V19C20 20 19 20.500 18 20.500C10 20 4 14 3.500 6C3.500 5 4 4 5 4Z"/>',
    'bag': '<path d="M5 8H19L20.500 20H3.500ZM8.500 10V7C8.500 2.500 15.500 2.500 15.500 7V10"/>',
    'tiktok': '<path d="M13 3V16C13 21 6 21 6 16.500C6 13.500 8.500 12.500 10 13M13 3C13 6.500 16 8 18.500 8"/>',
    'facebook': '<path d="M14 21V13H17L17.500 9.500H14V7.500C14 6 15 6 17.500 6V3C12 2.500 10.500 4 10.500 7V9.500H7.500V13H10.500V21"/>',
    'instagram': '<rect x="4" y="4" width="16" height="16" rx="5"/><circle cx="12" cy="12" r="3.700"/><path d="M16.500 7.500V7.600"/>',
    'x': '<path d="M4.500 4H8.500L19.500 20H15.500ZM19 4L13.300 10.600M10.700 13.400L5 20"/>',
    'youtube': '<rect x="2.500" y="5.500" width="19" height="13" rx="4"/><path d="M10 9.200V14.800L15 12Z"/>',
    'google': '<path d="M19.500 7.500C15.500 2 4 3.500 4 12C4 20.500 19.500 21.500 20 12H12.500"/>',
    'email': '<path d="M3 6H21V18H3ZM3 7L12 13L21 7"/>',
    'website': '<circle cx="12" cy="12" r="8.500"/><path d="M3.500 12H20.500M12 3.500C8 8 8 16 12 20.500C16 16 16 8 12 3.500Z"/>',
    'open': '<path d="M10 5H5V19H19V14M14 4H20V10M20 4L11 13"/>',
    'next': '<path d="M15 6L9 12L15 18"/>',
    'check': '<path d="M5 12.500L10 17.500L19 7"/>',
    'edit': '<path d="M4 20L5 15.500L16 4.500L19.500 8L8.500 19ZM14 6.500L17.500 10"/>',
    'trash': '<path d="M5 7H19M10 7V4H14V7M7 7L8 20H16L17 7"/>',
    'plus': '<path d="M12 5V19M5 12H19"/>',
    'copy': '<rect x="8.500" y="8.500" width="12" height="12" rx="3"/><path d="M15.500 5.500C15.500 4 15 3.500 13.500 3.500H6C4 3.500 3.500 4 3.500 6V13.500C3.500 15 4 15.500 5.500 15.500"/>',
    'download': '<path d="M12 4V15M8 11.500L12 15.500L16 11.500M5 20H19"/>',
    'print': '<path d="M7 8V3.500H17V8M7 17H3.500V8.500H20.500V17H17M7 14H17V20.500H7Z"/>',
    'share': '<path d="M12 15V3M8 7L12 3L16 7M5 11V20H19V11"/>',
    'chat': '<path d="M4 5H20V16H11L6 20V16H4Z"/>',
    'drag': '<path d="M5 9H19M5 15H19"/>',
    'link': '<path d="M10 14L14 10M9 10.500L6 13.500C2.500 17 7 21.500 10.500 18L13.500 15M10.500 9L13.500 6C17 2.500 21.500 7 18 10.500L15 13.500"/>',
  };

  @override
  Widget build(BuildContext context) => SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="$stroke" '
        'stroke-linecap="round" stroke-linejoin="round">${_paths[name] ?? _paths['website']}</svg>',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
}

/// The icon in its tinted circle.
class StoreIconCircle extends StatelessWidget {
  const StoreIconCircle(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: switch (name) {
            'tiktok' || 'email' => EbColors.pinkTint,
            'instagram' || 'google' || 'call' => EbColors.goldTint,
            _ => EbColors.cyanTint,
          },
        ),
        child: StoreIcon(name),
      );
}

/// Name over a short left-to-right line, as in every list of numbers and links.
class StoreItemText extends StatelessWidget {
  const StoreItemText(this.title, this.line, {super.key});

  final String title;
  final String line;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ebText(15, 24, FontWeight.w700)),
          Text(
            line,
            textDirection: RegExp(r'[\u0600-\u06FF]').hasMatch(line) ? null : TextDirection.ltr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ebText(13, 20, FontWeight.w400, EbColors.inkSoft),
          ),
        ],
      );
}

/// A link as shoppers see it. Without [onTap] it is only a preview.
class StoreLinkRow extends StatelessWidget {
  const StoreLinkRow({super.key, required this.platform, required this.name, required this.handle, this.onTap});

  final String platform;
  final String name;
  final String handle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: EbColors.ground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: EbColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 16, 9),
            child: Row(
              children: [
                StoreIconCircle(platform),
                const SizedBox(width: 12),
                Expanded(child: StoreItemText(name, handle)),
                const SizedBox(width: 8),
                const SizedBox(width: 44, child: Center(child: StoreIcon('open', size: 19))),
              ],
            ),
          ),
        ),
      );
}

enum EbButtonKind { main, outline, quiet }

/// Pill button with exact design colours, the same in both apps.
class EbButton extends StatelessWidget {
  const EbButton(
    this.label, {
    super.key,
    required this.onTap,
    this.icon,
    this.kind = EbButtonKind.main,
    this.small = false,
    this.loading = false,
  });

  final String label;
  final String? icon;
  final VoidCallback? onTap;
  final EbButtonKind kind;
  final bool small;
  final bool loading;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: Material(
          color: switch (kind) {
            EbButtonKind.main => EbColors.cyan,
            EbButtonKind.outline => EbColors.ground,
            EbButtonKind.quiet => EbColors.navOpen,
          },
          shape: StadiumBorder(
            side: kind == EbButtonKind.outline ? const BorderSide(color: EbColors.cyan, width: 2) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: loading ? null : onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: small ? 44 : 50),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: small ? 14 : 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (loading)
                      const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: EbColors.ink),
                      )
                    else if (icon != null)
                      StoreIcon(icon!, size: 20),
                    if (loading || icon != null) const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ebText(small ? 14 : 16, 24, FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

/// Ink text on a cyan line, for a quiet action under a button.
class EbTextLink extends StatelessWidget {
  const EbTextLink(this.label, {super.key, required this.onTap, this.icon});

  final String label;
  final String? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EbRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[StoreIcon(icon!, size: 20), const SizedBox(width: 6)],
              DecoratedBox(
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: EbColors.cyan, width: 2))),
                child: Text(label, style: ebText(15, 24, FontWeight.w600)),
              ),
            ],
          ),
        ),
      );
}

/// The store address in its pill, with a copy button.
class StoreUrlField extends StatelessWidget {
  const StoreUrlField({super.key, required this.url, required this.copyLabel, required this.onCopied});

  final String url;
  final String copyLabel;
  final VoidCallback onCopied;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 3, 3, 3),
        decoration: BoxDecoration(
          color: EbColors.ground,
          borderRadius: BorderRadius.circular(EbRadius.pill),
          border: Border.all(color: EbColors.controlLine),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                url.replaceFirst(RegExp('^https?://'), ''),
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ebText(15, 24, FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            EbButton(
              copyLabel,
              icon: 'copy',
              kind: EbButtonKind.quiet,
              small: true,
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: url));
                onCopied();
              },
            ),
          ],
        ),
      );
}

/// The code of [url]. Highest error correction, because the mark covers the middle.
/// Keep a white margin around it.
class StoreQr extends StatelessWidget {
  const StoreQr(this.url, {super.key, required this.size, required this.label});

  final String url;
  final double size;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: label,
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: CustomPaint(painter: _QrPainter(_matrix(url)))),
              Container(
                width: size * .21,
                height: size * .21,
                padding: EdgeInsets.all(size * .015),
                decoration: BoxDecoration(
                  color: EbColors.ground,
                  borderRadius: BorderRadius.circular(size * .05),
                ),
                child: Image.asset(_markAsset),
              ),
            ],
          ),
        ),
      );
}

QrImage _matrix(String url) => QrImage(QrCode.fromData(data: url, errorCorrectLevel: QrErrorCorrectLevel.H));

void _paintQr(Canvas canvas, QrImage qr, Rect area) {
  final paint = Paint()
    ..color = EbColors.ink
    ..isAntiAlias = false;
  final cell = area.width / qr.moduleCount;
  for (var row = 0; row < qr.moduleCount; row++) {
    for (var col = 0; col < qr.moduleCount; col++) {
      if (!qr.isDark(row, col)) continue;
      canvas.drawRect(
        Rect.fromLTRB(
          area.left + col * cell,
          area.top + row * cell,
          area.left + (col + 1) * cell,
          area.top + (row + 1) * cell,
        ),
        paint,
      );
    }
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.qr);

  final QrImage qr;

  @override
  void paint(Canvas canvas, Size size) => _paintQr(canvas, qr, Offset.zero & size);

  @override
  bool shouldRepaint(_QrPainter old) => old.qr != qr;
}

/// The card people save, send and print: store name, code, line, address, logo.
Future<Uint8List> storePosterPng({required String url, required String name, required String line}) async {
  Future<ui.Image> load(String asset) async {
    final codec = await ui.instantiateImageCodec((await rootBundle.load(asset)).buffer.asUint8List());
    return (await codec.getNextFrame()).image;
  }

  final mark = await load(_markAsset), logo = await load(_logoAsset);
  ebText(20, 32, FontWeight.w700);
  await GoogleFonts.pendingFonts().catchError((_) => <void>[]);

  const size = Size(1080, 1500);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final white = Paint()..color = EbColors.ground;
  final smooth = Paint()..filterQuality = FilterQuality.high;
  canvas.drawRect(Offset.zero & size, Paint()..color = EbColors.cyan);

  void text(String value, double y, double fontSize, FontWeight weight, TextDirection direction) {
    TextPainter painter;
    var fit = fontSize;
    do {
      painter = TextPainter(
        text: TextSpan(text: value, style: ebText(fit, fit * 1.5, weight)),
        textDirection: direction,
        maxLines: 1,
      )..layout();
      fit -= 4;
    } while (painter.width > 960 && fit > 24);
    painter
      ..ellipsis = '…'
      ..layout(maxWidth: 960)
      ..paint(canvas, Offset((size.width - painter.width) / 2, y - painter.height / 2));
  }

  void picture(ui.Image image, Rect area) =>
      canvas.drawImageRect(image, Offset.zero & Size(image.width + .0, image.height + .0), area, smooth);

  text(name, 110, 64, FontWeight.w700, TextDirection.rtl);
  canvas.drawRRect(RRect.fromLTRBR(130, 200, 950, 1020, const Radius.circular(64)), white);
  const code = Rect.fromLTWH(210, 280, 660, 660);
  _paintQr(canvas, _matrix(url), code);
  final middle = Rect.fromCenter(center: code.center, width: code.width * .21, height: code.width * .21);
  canvas.drawRRect(RRect.fromRectAndRadius(middle, Radius.circular(middle.width * .24)), white);
  picture(mark, middle.deflate(middle.width * .07));
  text(line, 1100, 44, FontWeight.w700, TextDirection.rtl);
  text(url.replaceFirst(RegExp('^https?://'), ''), 1170, 34, FontWeight.w600, TextDirection.ltr);
  const logoHeight = 170.0;
  final logoArea = Rect.fromLTWH(
    540 - logoHeight * logo.width / logo.height / 2,
    1256,
    logoHeight * logo.width / logo.height,
    logoHeight,
  );
  canvas.drawRRect(
    RRect.fromLTRBR(logoArea.left - 28, 1236, logoArea.right + 28, 1446, const Radius.circular(32)),
    white,
  );
  picture(logo, logoArea);

  final image = await recorder.endRecording().toImage(size.width.toInt(), size.height.toInt());
  return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
}

/// Puts the card in the phone's photos. False when the person refused or it failed.
Future<bool> savePosterToPhotos(Uint8List png, String url) async {
  final permissions = FileDownloader().permissions;
  final needed = Platform.isIOS ? PermissionType.iosAddToPhotoLibrary : PermissionType.androidSharedStorage;
  var status = await permissions.status(needed);
  if (status != PermissionStatus.granted) status = await permissions.request(needed);
  if (status != PermissionStatus.granted) return false;

  final code = Uri.parse(url).pathSegments.lastOrNull ?? 'store';
  final stamp = math.max(0, DateTime.now().millisecondsSinceEpoch ~/ 1000);
  final file = File('${(await getTemporaryDirectory()).path}/el-bazar-$code-$stamp.png');
  await file.writeAsBytes(png);
  return await FileDownloader().moveFileToSharedStorage(file.path, SharedStorage.images, mimeType: 'image/png') != null;
}
