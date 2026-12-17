import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/module_model.dart';
import 'package:sixam_mart/common/widgets/add_favourite_view.dart';
import 'package:sixam_mart/common/widgets/brand_add_button.dart';
import 'package:sixam_mart/common/widgets/cart_count_view.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/not_available_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/common/widgets/store_verified_avatar.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class FoodItemCard extends StatelessWidget {
  final Item data;
  final double width;
  final bool inStore;
  final bool isCampaign;
  final bool isFeatured;
  final int? index;
  final VoidCallback? onBeforeTap;
  final int? availableStock;

  const FoodItemCard({
    super.key,
    required this.data,
    required this.width,
    this.inStore = false,
    this.isCampaign = false,
    this.isFeatured = false,
    required this.index,
    this.onBeforeTap,
    this.availableStock,
  });

  void _handleTap(BuildContext context) {
    onBeforeTap?.call();
    if (isFeatured && Get.find<SplashController>().moduleList != null) {
      for (ModuleModel module in Get.find<SplashController>().moduleList!) {
        if (module.id == data.moduleId) {
          Get.find<SplashController>().setModule(module);
          break;
        }
      }
    }
    Get.find<ItemController>().navigateToItemPage(
      data,
      context,
      inStore: inStore,
      isCampaign: isCampaign,
      availableStock: availableStock,
    );
  }

  Widget _tagWidget(BuildContext context, String image) {
    return Container(
      height: 24,
      width: 24,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(2),
      margin: const EdgeInsets.only(right: Dimensions.paddingSizeExtraSmall),
      child: CustomAssetImageWidget(image, fit: BoxFit.fill),
    );
  }

  static double heightFor(double width) => (width - 2) * _imageRatio + 128;

  static const double _imageRatio = 0.85;

  Widget _badge(
    BuildContext context,
    String label, {
    IconData? icon,
    bool filled = false,
    TextDirection? textDirection,
  }) {
    final Color brand = Theme.of(context).primaryColor;
    return Container(
      constraints: BoxConstraints(maxWidth: width * 0.6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: filled ? brand : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: brand),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: textDirection,
              style: robotoBold.copyWith(
                fontSize: Dimensions.fontSizeExtraSmall,
                color: filled ? Colors.white : brand,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens tokens = ProfileTokens.of(context);
    final bool showHalal =
        (data.isStoreHalalActive ?? false) && (data.isHalalItem ?? false);
    final bool showOrganic =
        (data.organic == 1 && data.moduleType == 'grocery');
    final bool showVeg =
        Get.find<SplashController>()
            .configModel!
            .moduleConfig!
            .module!
            .vegNonVeg! &&
        Get.find<SplashController>().configModel!.toggleVegNonVeg! &&
        data.veg == 1;
    final bool isAvailable = DateConverter.isAvailable(
      data.availableTimeStarts,
      data.availableTimeEnds,
    );
    final bool hasDiscount = data.discount != null && data.discount! > 0;
    final String currencySymbol =
        Get.find<SplashController>().configModel!.currencySymbol ?? '\$';

    return Align(
      alignment: Alignment.topCenter,
      child: CustomInkWell(
        onTap: () => _handleTap(context),
        radius: Dimensions.radiusLarge,
        child: Container(
          width: width,
          clipBehavior: Clip.antiAlias,
          decoration: tokens.cardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: (width - 2) * _imageRatio,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomImage(
                        image: data.imageFullUrl ?? '',
                        fit: BoxFit.cover,
                        cacheWidth: ImageCacheHelper.pixels(context, width),
                      ),
                    ),

                    Positioned(
                      top: Dimensions.paddingSizeSmall,
                      left: Dimensions.paddingSizeSmall,
                      child: Row(
                        children: [
                          if (showHalal) _tagWidget(context, Images.halalTag),
                          if (showOrganic)
                            _tagWidget(context, Images.organicTag),
                          if (showVeg) _tagWidget(context, Images.vegTag),
                        ],
                      ),
                    ),

                    Positioned(
                      left: Dimensions.paddingSizeSmall,
                      bottom: Dimensions.paddingSizeSmall,
                      right: 48,
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          if (hasDiscount)
                            _badge(
                              context,
                              '-${data.discount!.toStringAsFixed(data.discount! % 1 == 0 ? 0 : 1)}${data.discountType == "percent" ? "%" : currencySymbol}',
                              filled: true,
                              textDirection: TextDirection.ltr,
                            ),
                          if (data.freeDelivery ?? false)
                            _badge(
                              context,
                              'Free',
                              icon: Icons.pedal_bike_rounded,
                            ),
                          if (data.offerLabel != null)
                            _badge(
                              context,
                              data.offerLabel!,
                              icon: Icons.discount_outlined,
                            ),
                        ],
                      ),
                    ),

                    Positioned(
                      right: Dimensions.paddingSizeSmall,
                      bottom: Dimensions.paddingSizeSmall,
                      child: CartCountView(
                        item: data,
                        index: index,
                        onBeforeAdd: onBeforeTap,
                        availableStock: availableStock,
                        inStore: inStore,
                        addBuilder: (context, isAdding) => BrandAddButton(isAdding: isAdding),
                      ),
                    ),

                    if (!isAvailable) const NotAvailableWidget(radius: 0),

                    AddFavouriteView(
                      top: Dimensions.paddingSizeSmall,
                      right: Dimensions.paddingSizeSmall,
                      item: data,
                      storeId: null,
                      size: 18,
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.name ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: robotoSemiBold.copyWith(
                        color: tokens.text,
                        fontSize: Dimensions.fontSizeDefault,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),

                    Row(
                      children: [
                        // Inside the store's own page the store is already known, so only the rating stays.
                        if (!inStore) ...[
                          StoreVerifiedAvatar(
                            imageUrl:
                                data.storeLogoFullUrl ??
                                data.storeImageFullUrl ??
                                '',
                            isVerified: data.verifiedSeller == 1,
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              data.storeName ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: robotoRegular.copyWith(
                                color: tokens.textSecondary,
                                fontSize: Dimensions.fontSizeSmall,
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        if (data.avgRating! > 0) ...[
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: Color(0xFFF5A623),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            data.avgRating?.toStringAsFixed(1) ?? '0.0',
                            style: robotoSemiBold.copyWith(
                              color: tokens.text,
                              fontSize: Dimensions.fontSizeSmall,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),

                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: 6,
                      children: [
                        Text(
                          PriceConverter.convertPrice(
                            data.price,
                            discount: data.discount,
                            discountType: data.discountType,
                          ),
                          textDirection: TextDirection.ltr,
                          style: robotoBold.copyWith(
                            color: Theme.of(context).primaryColor,
                            fontSize: Dimensions.fontSizeLarge,
                          ),
                        ),
                        if (hasDiscount)
                          Text(
                            PriceConverter.convertPrice(data.price),
                            textDirection: TextDirection.ltr,
                            style: robotoRegular.copyWith(
                              color: tokens.textMuted,
                              fontSize: Dimensions.fontSizeSmall,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// Product card used across the home strips. Shows a full-width photo with diet tags, discount and
// free-delivery badges, favourite toggle and a brand add button, then the item name, store, rating
// and price. Adds to cart from the card and opens the item on tap, honouring any stock cap it is given.
