import 'package:zeina/themes/eb_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class KRatingBar extends StatelessWidget {
  const KRatingBar({
    super.key,
    required this.rating,
    this.onRatingUpdate,
    this.itemSize = 20,
  });

  final double rating;
  final double itemSize;
  final void Function(double)? onRatingUpdate;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: onRatingUpdate == null,
      child: RatingBar(
        glow: false,
        itemSize: itemSize,
        initialRating: rating,
        allowHalfRating: false,
        ratingWidget: RatingWidget(
          full: const Icon(Icons.star, color: EbColors.gold),
          half: const Icon(Icons.star, color: EbColors.gold),
          empty: const Icon(Icons.star_border, color: EbColors.gold),
        ),
        onRatingUpdate: onRatingUpdate ?? (value) {},
      ),
    );
  }
}
