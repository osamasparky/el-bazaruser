import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/feature/products/controller/product_ctrl.dart';
import 'package:zeina/feature/safety/repository/safety_repo.dart';
import 'package:zeina/widgets/widgets.dart';

/// Settings > Blocked: stores and customers this account blocked.
class BlockedListView extends ConsumerWidget {
  const BlockedListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.tr;
    final blocked = ref.watch(blockedListProvider);
    return Scaffold(
      appBar: KAppBar(
        title: Text(tr.blocked_list),
        leading: SquareButton.backButton(onPressed: () => context.pop()),
      ),
      body: blocked.when(
        error: (e, s) => ErrorView(e, s, invalidate: blockedListProvider),
        loading: () => Loader.list(),
        data: (items) {
          if (items.isEmpty) return Center(child: Text(tr.blocked_empty));
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, index) {
              final item = items[index];
              return ListTile(
                leading: Icon(item.isSeller ? Icons.storefront_outlined : Icons.person_outline_rounded),
                title: Text(item.name),
                trailing: OutlinedButton(
                  onPressed: () async {
                    final res = await ref.read(safetyRepoProvider).unblock(item.id);
                    res.fold((l) => Toaster.showError(l), (r) {
                      Toaster.showSuccess(r.data.message);
                      ref.invalidate(blockedListProvider);
                      ref.invalidate(productCtrlProvider);
                    });
                  },
                  child: Text(tr.unblock),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
