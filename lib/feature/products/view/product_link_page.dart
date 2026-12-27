import 'package:zeina/_core/_core.dart';
import 'package:zeina/routes/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// website product id (+ optional campaign slug) -> {uid, is_digital, campaign_uid}
final _productLinkProvider = FutureProvider.family<Map?, (String, String?)>((ref, args) async {
  final (id, camp) = args;
  final res = await DioClient(ref).get(
    '/product-link/${Uri.encodeComponent(id)}',
    queryParameters: {if (camp != null && camp.isNotEmpty) 'camp': camp},
  );
  return (res.data is Map ? res.data['data'] : null) as Map?;
});

/// Opened by a shared website link (App Links / Universal Links):
/// https://el-bazar.net/product/{slug}/{id}[/{campaign-slug}]
/// https://el-bazar.net/digital/product/{slug}/{id}
///
/// The website link carries the numeric product id; the app loads products
/// by uid, so the backend translates it first, then the product page opens.
class ProductLinkPage extends ConsumerStatefulWidget {
  const ProductLinkPage({super.key, required this.id, this.campaignSlug});

  final String id;
  final String? campaignSlug;

  @override
  ConsumerState<ProductLinkPage> createState() => _ProductLinkPageState();
}

class _ProductLinkPageState extends ConsumerState<ProductLinkPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    String? uid;
    bool isDigital = false;
    String? campaignUid;
    try {
      final data = await ref.read(_productLinkProvider((widget.id, widget.campaignSlug)).future);
      uid = data?['uid']?.toString();
      isDigital = data?['is_digital'] == true;
      campaignUid = data?['campaign_uid']?.toString();
    } catch (e) {
      Logger(e, 'ProductLink');
    }

    if (!mounted) return;

    if (uid == null || uid.isEmpty) {
      context.go(RouteNames.home.path);
      return;
    }

    RouteNames.productDetails.goNamed(
      context,
      pathParams: {'id': uid},
      query: {
        'isRegular': isDigital ? 'false' : 'true',
        if (campaignUid != null && campaignUid.isNotEmpty) 'cid': campaignUid,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
