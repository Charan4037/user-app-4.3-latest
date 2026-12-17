import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/add_favourite_view.dart';
import 'package:sixam_mart/common/widgets/brand_add_button.dart';
import 'package:sixam_mart/common/widgets/cart_count_view.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/not_available_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/common/widgets/store_verified_avatar.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class DishCard extends StatelessWidget {
  final Item item;
  final double? width;
  final int index;
  const DishCard({super.key, required this.item, this.width, required this.index});

  @override
  Widget build(BuildContext context) {
    final double? startingPrice = Get.find<ItemController>().getStartingPrice(item);
    final bool hasDiscount = (item.discount ?? 0) > 0;
    final String currentPrice = PriceConverter.convertPrice(
      startingPrice, discount: item.discount, discountType: item.discountType,
    );
    final String previousPrice = hasDiscount ? PriceConverter.convertPrice(startingPrice) : '';
    final String? discountLabel = hasDiscount
        ? PriceConverter.percentageCalculation('${startingPrice ?? 0}', '${item.discount}', item.discountType ?? 'percent')
        : null;
    final String storeName = item.storeName ?? '';
    final String title = item.name ?? '';
    final bool showHalal = (item.isStoreHalalActive ?? false) && (item.isHalalItem ?? false);

    final ProfileTokens tokens = ProfileTokens.of(context);

    return Container(
      width: width,
      clipBehavior: Clip.antiAlias,
      decoration: tokens.cardDecoration(),
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _TrendingDishPreview(imageUrl: item.imageFullUrl ?? '', showHalal: showHalal, item: item, index: index, discountLabel: discountLabel),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault - 2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                title,
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(color: tokens.text, fontSize: Dimensions.fontSizeDefault, height: 1.15),
              ),
              const SizedBox(height: 6),
              Row(mainAxisSize: MainAxisSize.min, children: [
                StoreVerifiedAvatar(
                  imageUrl: item.storeImageFullUrl ?? item.storeLogoFullUrl,
                  isVerified: item.verifiedSeller == 1,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    storeName,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoRegular.copyWith(color: tokens.textSecondary, fontSize: Dimensions.fontSizeSmall),
                  ),
                ),
              ]),
              const Spacer(),
              Text(
                currentPrice,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeExtraLarge),
              ),
              if (previousPrice.isNotEmpty)
                Text(
                  previousPrice,
                  style: robotoRegular.copyWith(color: tokens.textMuted, decoration: TextDecoration.lineThrough, fontSize: Dimensions.fontSizeSmall),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _TrendingDishPreview extends StatelessWidget {
  static const double _previewWidth = 118;

  final String imageUrl;
  final bool showHalal;
  final Item item;
  final int index;
  final String? discountLabel;
  const _TrendingDishPreview({required this.imageUrl, required this.showHalal, required this.item, required this.index, required this.discountLabel});

  @override
  Widget build(BuildContext context) {
    final bool isAvailable = DateConverter.isAvailable(item.availableTimeStarts, item.availableTimeEnds);

    return SizedBox(
      width: _previewWidth,
      child: Stack(
        children: [
          // Only the width axis is hinted so BoxFit.cover keeps the photo's aspect ratio.
          Positioned.fill(
            child: CustomImage(image: imageUrl, fit: BoxFit.cover, cacheWidth: ImageCacheHelper.pixels(context, _previewWidth)),
          ),

          if (discountLabel != null) Positioned(
            top: Dimensions.paddingSizeSmall, left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 3),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(Dimensions.radiusDefault)),
              ),
              child: Text(discountLabel!, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white)),
            ),
          ),

          if (showHalal) Positioned(
            bottom: Dimensions.paddingSizeSmall, left: Dimensions.paddingSizeSmall,
            child: Container(
              height: 20, width: 20,
              decoration: BoxDecoration(color: Theme.of(context).primaryColor, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: SvgPicture.asset(Images.halalTag),
            ),
          ),

          Positioned(
            right: 8, bottom: 8,
            child: CartCountView(
              item: item, index: index,
              addBuilder: (context, isAdding) => BrandAddButton(isAdding: isAdding),
            ),
          ),

          if(!isAvailable) const NotAvailableWidget(radius: 0),

          AddFavouriteView(
            top: Dimensions.paddingSizeSmall, right: Dimensions.paddingSizeSmall,
            item: item, storeId: null, size: 18,
          ),
        ],
      ),
    );
  }
}

// SUMMARY
// Dish card used in the Food home and cart. Shows the dish photo on the left with a discount badge, favourite and add button, and the dish name, store and price on the right.
