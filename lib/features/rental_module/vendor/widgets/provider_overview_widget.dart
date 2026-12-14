import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/closed_ribbon_badge.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/offer_cards.dart';
import 'package:sixam_mart/features/pro/controllers/pro_controller.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/screens/review_details_screen.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class ProviderOverviewWidget extends StatelessWidget {
  final TaxiVendorModel vendor;
  final bool isOpen;

  const ProviderOverviewWidget({
    super.key,
    required this.vendor,
    required this.isOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeDefault,
            0,
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).disabledColor.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      CustomImage(
                        image: vendor.logoFullUrl ?? '',
                        height: 44,
                        width: 44,
                        fit: BoxFit.cover,
                        cacheWidth: ImageCacheHelper.pixels(context, 44),
                      ),
                      if (!isOpen)
                        const Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: ClosedRibbonBadge(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeDefault),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: robotoBold.copyWith(
                        fontSize: Dimensions.fontSizeExtraLarge,
                      ),
                    ),
                    if ((vendor.address ?? '').isNotEmpty)
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: Theme.of(context).colorScheme.tertiary,
                            size: 14,
                          ),
                          Flexible(
                            child: Text(
                              vendor.address!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeSmall,
                                color: Theme.of(context).colorScheme.tertiary,
                              ),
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
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
          ),
          child: _StatsCard(vendor: vendor),
        ),

        GetBuilder<ProController>(builder: (proController) {
          final Widget? proCard = Get.find<SplashController>().proMemberStatus && Get.find<ProfileController>().proStatus
              ? buildProOfferCard(proController) : null;
          final List<OfferCardData> offers = <OfferCardData>[
            if ((vendor.discount?.discount ?? 0) > 0) OfferCardData.discount(
              discount: vendor.discount!.discount!, discountType: vendor.discount!.discountType,
              minPurchase: vendor.discount!.minPurchase, maxDiscount: vendor.discount!.maxDiscount,
            ),
            if (vendor.announcement == 1 && (vendor.announcementMessage ?? '').isNotEmpty) OfferCardData(
              title: 'announcement'.tr, message: vendor.announcementMessage!,
              imageUrl: Images.announcement, color: const Color(0xFFF1FFF9),
            ),
          ];
          if (proCard == null && offers.isEmpty) return const SizedBox.shrink();
          return OfferCardsRow(cards: <Widget>[
            ?proCard,
            ...offers.map((OfferCardData offer) => OfferCard(data: offer)),
          ]);
        }),
        const SizedBox(height: Dimensions.paddingSizeDefault),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  final TaxiVendorModel vendor;

  const _StatsCard({required this.vendor});

  @override
  Widget build(BuildContext context) {
    final int ratingCount = vendor.ratingCount ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: Dimensions.paddingSizeSmall,
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              // Nothing to open for a provider nobody has rated.
              onTap: ratingCount > 0
                  ? () => Get.to(
                      () => ReviewDetailsScreen(
                        providerID: vendor.id,
                        providerName: vendor.name,
                      ),
                    )
                  : null,
              child: _StatItem(
                icon: Icons.star,
                iconColor: const Color(0xFFFFA000),
                value: (vendor.avgRating ?? 0).toStringAsFixed(1),
                label:
                    '$ratingCount ${ratingCount > 1 ? 'reviews'.tr : 'review'.tr}',
              ),
            ),
          ),
          Container(width: 1, height: 42, color: const Color(0xFFE2E2E2)),
          Expanded(
            child: _StatItem(
              value: vendor.deliveryTime ?? '',
              label: 'approx_pickup_time'.tr,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final String value;
  final String label;

  const _StatItem({
    this.icon,
    this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 3),
            ],
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: Theme.of(
              context,
            ).textTheme.bodyLarge!.color!.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

// SUMMARY
// Overview block under the rental provider header. Holds the logo with a closed badge, name, address, a
// rating and pickup-time card that opens the reviews, then a row of discount, announcement and Pro cards.
