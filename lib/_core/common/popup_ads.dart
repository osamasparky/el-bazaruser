import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/locator.dart';
import 'package:zeina/routes/go_route_name.dart';

/// Popup ads set in the admin (Banner > Popup ads).
///
/// Each ad has places (home, a category, a store) with a "times" number:
/// how many times one phone sees it there. Counts live on the phone; the
/// admin can restart them (the ad's version changes).
class PopupAdPlacement {
  const PopupAdPlacement(this.place, this.target, this.maxViews);
  final String place;
  final String? target;
  final int maxViews;
}

class PopupAd {
  const PopupAd({
    required this.id,
    required this.version,
    required this.isVideo,
    required this.mediaUrl,
    required this.link,
    required this.placements,
    this.linkType = 'url',
    this.linkTarget,
  });

  final int id;
  final int version;
  final bool isVideo;
  final String mediaUrl;
  final String? link;
  final List<PopupAdPlacement> placements;

  /// none | product | shop | category | url (older servers send only [link]).
  final String linkType;

  /// Seller id for a store, category uid for a category.
  final String? linkTarget;

  static PopupAd? tryParse(Object? json) {
    if (json is! Map) return null;
    final url = json['media_url']?.toString() ?? '';
    final id = int.tryParse('${json['id']}');
    if (id == null || url.isEmpty) return null;
    final places = <PopupAdPlacement>[];
    for (final p in (json['placements'] as List? ?? const [])) {
      if (p is! Map) continue;
      places.add(PopupAdPlacement(
        p['place']?.toString() ?? '',
        p['target']?.toString(),
        int.tryParse('${p['max_views']}') ?? 1,
      ));
    }
    final link = json['link']?.toString();
    return PopupAd(
      id: id,
      version: int.tryParse('${json['version']}') ?? 1,
      isVideo: json['media_type'] == 'video',
      mediaUrl: url,
      link: (link == null || link.isEmpty) ? null : link,
      placements: places,
      linkType: json['link_type']?.toString() ?? 'url',
      linkTarget: json['link_target']?.toString(),
    );
  }
}

/// Loaded once per app run; a failure just means no popups.
final popupAdsProvider = FutureProvider<List<PopupAd>>((ref) async {
  try {
    final res = await DioClient(ref).get('/popup-ads');
    final data = res.data is Map ? res.data['data'] : null;
    final list = data is Map ? data['popups'] : null;
    if (list is! List) return const [];
    return list.map(PopupAd.tryParse).whereType<PopupAd>().toList();
  } catch (e) {
    Logger(e, 'PopupAds');
    return const [];
  }
});

/// Places already shown in this app run (one popup per place per run).
final Set<String> _shownThisRun = {};
bool _popupOpen = false;

/// Wrap a screen: when it opens, shows the first matching ad this phone has
/// not used up yet for [place] / [target].
class PopupAdGate extends ConsumerStatefulWidget {
  const PopupAdGate({super.key, required this.place, this.target, required this.child});

  /// home | category | shop
  final String place;

  /// category uid / seller id; null for home.
  final String? target;
  final Widget child;

  @override
  ConsumerState<PopupAdGate> createState() => _PopupAdGateState();
}

class _PopupAdGateState extends ConsumerState<PopupAdGate> {
  bool _checked = false;
  Timer? _timer;

  String get _placeKey => '${widget.place}:${widget.target ?? ''}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    if (_checked || _shownThisRun.contains(_placeKey)) return;
    _checked = true;

    final ads = await ref.read(popupAdsProvider.future);
    if (!mounted || ads.isEmpty) return;

    final prefs = locate<SharedPreferences>();
    for (final ad in ads) {
      for (final p in ad.placements) {
        final matches = p.place == widget.place && (widget.place == 'home' || p.target == widget.target);
        if (!matches) continue;
        final countKey = 'popup_ad_${ad.id}_v${ad.version}_$_placeKey';
        final seen = prefs.getInt(countKey) ?? 0;
        if (seen >= p.maxViews) continue;

        // Let the screen settle first.
        _timer = Timer(const Duration(milliseconds: 900), () async {
          if (!mounted || _popupOpen || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
          _shownThisRun.add(_placeKey);
          await prefs.setInt(countKey, seen + 1);
          if (!mounted) return;
          _popupOpen = true;
          try {
            await showGeneralDialog<void>(
              context: context,
              barrierDismissible: true,
              barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
              barrierColor: Colors.black.withValues(alpha: 0.6),
              transitionDuration: const Duration(milliseconds: 220),
              pageBuilder: (ctx, a1, a2) => _PopupAdDialog(ad: ad),
              transitionBuilder: (ctx, a, a2, child) => FadeTransition(
                opacity: a,
                child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: child),
              ),
            );
          } finally {
            _popupOpen = false;
          }
        });
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _PopupAdDialog extends StatelessWidget {
  const _PopupAdDialog({required this.ad});
  final PopupAd ad;

  Future<void> _open(BuildContext context) async {
    final link = ad.link;
    if (link == null) return;
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    final router = GoRouter.of(context);
    Navigator.of(context).pop();

    final target = ad.linkTarget;
    if (target != null && target.isNotEmpty) {
      if (ad.linkType == 'shop') {
        unawaited(router.pushNamed(RouteNames.store.name, pathParameters: {'id': target}));
        return;
      }
      if (ad.linkType == 'category') {
        unawaited(router.pushNamed(RouteNames.categoryProducts.name, pathParameters: {'id': target}));
        return;
      }
    }

    final host = uri.host.toLowerCase();
    final inApp = (host == 'el-bazar.net' || host == 'www.el-bazar.net') &&
        (uri.path.startsWith('/product/') || uri.path.startsWith('/digital/product/'));
    if (inApp) {
      unawaited(router.push(uri.path));
    } else {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final media = ad.isVideo
        ? _PopupVideo(url: ad.mediaUrl)
        : CachedNetworkImage(
            imageUrl: ad.mediaUrl,
            fit: BoxFit.contain,
            placeholder: (c, u) => const SizedBox(
              width: 220,
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (ctx, u, e) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (Navigator.of(ctx).canPop()) Navigator.of(ctx).pop();
              });
              return const SizedBox.shrink();
            },
          );

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: size.width * 0.88, maxHeight: size.height * 0.78),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: ad.link == null ? null : () => _open(context),
                    child: media,
                  ),
                ),
              ),
              PositionedDirectional(
                top: -12,
                end: -12,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 3,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.close_rounded, size: 22, color: Colors.black87),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plays muted and loops; a button turns the sound on.
class _PopupVideo extends StatefulWidget {
  const _PopupVideo({required this.url});
  final String url;

  @override
  State<_PopupVideo> createState() => _PopupVideoState();
}

class _PopupVideoState extends State<_PopupVideo> {
  late final VideoPlayerController _ctrl = VideoPlayerController.networkUrl(Uri.parse(widget.url));
  bool _ready = false;
  bool _muted = true;

  @override
  void initState() {
    super.initState();
    _ctrl.initialize().then((_) async {
      await _ctrl.setVolume(0);
      await _ctrl.setLooping(true);
      await _ctrl.play();
      if (mounted) setState(() => _ready = true);
    }).catchError((Object e) {
      Logger(e, 'PopupVideo');
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const SizedBox(
        width: 220,
        height: 220,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return AspectRatio(
      aspectRatio: _ctrl.value.aspectRatio,
      child: Stack(
        children: [
          Positioned.fill(child: VideoPlayer(_ctrl)),
          PositionedDirectional(
            bottom: 8,
            start: 8,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  setState(() => _muted = !_muted);
                  _ctrl.setVolume(_muted ? 0 : 1);
                },
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child:
                      Icon(_muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: Colors.white, size: 20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
