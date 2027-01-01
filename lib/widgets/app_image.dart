import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/widgets/shimmer.dart';
import 'package:zeina/widgets/widgets.dart';
import 'package:extended_image/extended_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';

class HostedImage extends StatelessWidget {
  const HostedImage(
    this.url, {
    super.key,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.enablePreviewing = false,
    this.onImgTap,
    this.errorIcon,
  });

  const HostedImage.square(
    this.url, {
    super.key,
    double? dimension,
    this.fit = BoxFit.cover,
    this.enablePreviewing = false,
    this.onImgTap,
    this.errorIcon,
  })  : height = dimension,
        width = dimension;

  final String url;
  final BoxFit fit;
  final double? height;
  final double? width;
  final IconData? errorIcon;
  final void Function()? onImgTap;

  /// if [onImgTap] is null this will be ignored
  final bool enablePreviewing;

  /// The site sends the smaller WebP copy of a photo when it is accepted.
  static const headers = {'Accept': 'image/webp,image/*,*/*;q=0.8'};

  static ImageProvider provider(
    String url, {
    int? maxHeight,
    int? maxWidth,
  }) {
    return CachedNetworkImageProvider(
      url,
      headers: headers,
      maxHeight: maxHeight,
      maxWidth: maxWidth,
    );
  }

  @override
  Widget build(BuildContext context) {
    String secureUrl = url;

    // Decode at the size on screen, not the photo's full size (a 1600px photo in a
    // 150px card): less memory and no jank while scrolling lists.
    // Only the width is set (the shape is kept). With BoxFit.cover a photo wider than
    // the box is cut at the sides, so allow up to 1.5x for that before it goes soft.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    bool ok(double? v) => v != null && v.isFinite && v > 0;
    final side = ok(width) && ok(height) ? (width! > height! ? width! : height!) : (ok(width) ? width : null);
    final cacheW = side == null ? null : (side * dpr * (fit == BoxFit.cover ? 1.5 : 1)).round();
    final cacheH = cacheW == null && ok(height) ? (height! * dpr).round() : null;

    return InkWell(
      borderRadius: BorderRadius.circular(100),
      hoverColor: Colors.transparent,
      onTap: enablePreviewing ? () => RouteNames.photoView.pushNamed(context, extra: secureUrl) : onImgTap,
      child: CachedNetworkImage(
        httpHeaders: headers,
        imageUrl: secureUrl,
        height: height,
        width: width,
        fit: fit,
        memCacheWidth: cacheW,
        memCacheHeight: cacheH,
        fadeInDuration: const Duration(milliseconds: 200),
        progressIndicatorBuilder: (context, url, _) => KShimmer.card(height: height ?? 50, width: width ?? 50),
        errorWidget: (context, url, _) => SizedBox(
          height: height ?? 50,
          width: width ?? 50,
          child: Icon(errorIcon ?? Icons.image_not_supported_rounded),
        ),
      ),
    );
  }
}

class PhotoView extends HookWidget {
  const PhotoView(this.image, {super.key});

  PhotoView.network(String url, {super.key}) : image = ExtendedNetworkImageProvider(url);

  PhotoView.file(File file, {super.key}) : image = ExtendedFileImageProvider(file);

  PhotoView.asset(String asset, {super.key}) : image = ExtendedAssetImageProvider(asset);

  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ExtendedImageGesturePageView.builder(
        itemCount: 1,
        itemBuilder: (ctx, i) => ExtendedImage(
          image: image,
          fit: BoxFit.contain,
          mode: ExtendedImageMode.gesture,
          onDoubleTap: (d) => context.pop(),
          loadStateChanged: (state) {
            if (state.extendedImageLoadState == LoadState.loading) {
              return KShimmer.card(
                padding: const EdgeInsets.all(20),
                height: state.extendedImageInfo?.image.height.toDouble(),
                width: state.extendedImageInfo?.image.width.toDouble(),
              );
            }
            if (state.extendedImageLoadState == LoadState.failed) {
              return const Icon(Icons.image_not_supported_rounded, size: 30);
            }
            return null;
          },
        ),
      ),
    );
  }
}
