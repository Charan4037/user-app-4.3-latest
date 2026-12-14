import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/category/domain/models/category_model.dart';
import 'package:sixam_mart/features/dashboard/widgets/category_section.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

const double _tileSize = 74;
const int _visibleCategories = 6;

// Room for two lines of label at the device's own text scale; the label ellipsizes within it.
double _cellHeight(BuildContext context) {
  final double labelHeight = MediaQuery.textScalerOf(context).scale(Dimensions.fontSizeSmall) * 1.6 * 2;
  return _tileSize + Dimensions.paddingSizeSmall + labelHeight;
}

class VehicleCategoryListWidget extends StatelessWidget {
  final List<CategoryModel> categories;
  final void Function(CategoryModel category)? onCategoryTap;
  const VehicleCategoryListWidget({super.key, required this.categories, this.onCategoryTap});

  @override
  Widget build(BuildContext context) {
    final bool hasMore = categories.length > _visibleCategories;

    return SizedBox(
      height: _cellHeight(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
        itemCount: hasMore ? _visibleCategories + 1 : categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeDefault),
        itemBuilder: (BuildContext context, int index) {
          if(hasMore && index == _visibleCategories) {
            return _tile(
              context,
              onTap: () => seeMoreCategoryAction(categories, onCategoryTap: onCategoryTap),
              label: 'view_all'.tr,
              child: Center(child: Container(
                height: 38, width: 38,
                decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.2), shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward_rounded, color: Colors.blue, size: 22),
              )),
            );
          }

          final CategoryModel category = categories[index];
          return _tile(
            context,
            onTap: onCategoryTap != null ? () => onCategoryTap!(category) : null,
            label: category.name ?? '',
            // Cover, so a photo fills the tile while a cut-out sits on the tile's own grey.
            child: CustomImage(
              image: category.imageFullUrl ?? '', fit: BoxFit.cover,
              height: _tileSize, width: _tileSize,
              cacheWidth: ImageCacheHelper.pixels(context, _tileSize),
            ),
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, {required Widget child, required String label, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      child: SizedBox(
        width: _tileSize,
        child: Column(children: [
          Container(
            height: _tileSize, width: _tileSize,
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          Expanded(child: Text(
            label, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
          )),
        ]),
      ),
    );
  }
}

class VehicleCategoryShimmer extends StatelessWidget {
  const VehicleCategoryShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final Color shimmerColor = Theme.of(context).disabledColor.withAlpha(60);

    return SizedBox(
      height: _cellHeight(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeDefault),
        itemBuilder: (_, _) => Shimmer(
          duration: const Duration(seconds: 2),
          child: SizedBox(width: _tileSize, child: Column(children: [
            Container(
              height: _tileSize, width: _tileSize,
              decoration: BoxDecoration(
                color: shimmerColor, borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Expanded(child: Align(alignment: Alignment.topCenter, child: Container(
              height: 10, width: 60,
              decoration: BoxDecoration(color: shimmerColor, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
            ))),
          ])),
        ),
      ),
    );
  }
}

// SUMMARY
// The browse by categories strip on the rental home: one rounded tile per vehicle category with its
// name beneath, a view all tile once there are more than six, and the shimmer that holds the strip's
// place while the categories load.
