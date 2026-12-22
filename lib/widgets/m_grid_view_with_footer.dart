import 'package:zeina/_core/_core.dart';
import 'package:zeina/models/models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class MGridViewWithFooter extends StatelessWidget {
  const MGridViewWithFooter({
    super.key,
    this.pagination,
    this.onNext,
    this.onPrevious,
    required this.crossAxisCount,
    this.mainAxisSpacing,
    this.crossAxisSpacing,
    required this.builder,
    this.itemCount,
    this.shrinkWrap = false,
    this.physics,
  });

  final PaginationInfo? pagination;
  final Function()? onNext;
  final Function()? onPrevious;
  final int crossAxisCount;
  final double? mainAxisSpacing;
  final double? crossAxisSpacing;
  final Widget? Function(BuildContext, int) builder;
  final int? itemCount;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      shrinkWrap: shrinkWrap,
      clipBehavior: Clip.none,
      physics: physics,
      slivers: [
        SliverMasonryGrid(
          mainAxisSpacing: mainAxisSpacing ?? 0,
          crossAxisSpacing: crossAxisSpacing ?? 0,
          gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
          ),
          delegate: SliverChildBuilderDelegate(
            builder,
            childCount: itemCount,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        if (pagination != null)
          SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (pagination?.prevPageUrl != null)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.colors.secondary,
                    ),
                    onPressed: () => onPrevious?.call(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    label: Text(context.tr.previous),
                  ),
                const SizedBox(width: 10),
                if (pagination?.nextPageUrl != null)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.colors.secondary,
                    ),
                    onPressed: () => onNext?.call(),
                    icon: Text(context.tr.next),
                    label: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
                  ),
                const SizedBox(width: 10),
              ],
            ),
          ),
      ],
    );
  }
}
