import 'package:zeina/_core/_core.dart';
import 'package:zeina/models/models.dart';
import 'package:zeina/routes/routes.dart';
import 'package:zeina/widgets/app_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class BrandShowcase extends ConsumerWidget {
  const BrandShowcase({super.key, required this.brands});

  final List<BrandData> brands;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.builder(
      shrinkWrap: true,
      clipBehavior: Clip.none,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: brands.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: context.onMobile ? 3 : 5,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final brand = brands[index];
        return InkWell(
          borderRadius: defaultRadius,
          onTap: () => RouteNames.brandProducts.pushNamed(context, pathParams: {'id': brand.uid}),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(width: 0, color: context.colors.secondaryContainer),
              borderRadius: defaultRadius,
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: context.onMobile ? 50 : 70,
                    width: context.onMobile ? 50 : 70,
                    decoration: BoxDecoration(
                      borderRadius: defaultRadius,
                      image: DecorationImage(
                        fit: BoxFit.fitHeight,
                        image: HostedImage.provider(brand.logo),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    brand.name,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
