import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/not_available_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/common/widgets/title_widget.dart';
import 'package:sixam_mart/features/item/controllers/campaign_controller.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';


class JustForYouSection extends StatefulWidget {
  final String? title;
  const JustForYouSection({super.key, this.title});

  @override
  State<JustForYouSection> createState() => _JustForYouSectionState();
}

class _JustForYouSectionState extends State<JustForYouSection> {
  @override
  void initState() {
    super.initState();
    final CampaignController campaignController = Get.find<CampaignController>();
    if (campaignController.itemCampaignList == null) {
      campaignController.getItemCampaignList(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const double cardWidth = 124;
    const double cardHeight = 156;

    return GetBuilder<CampaignController>(builder: (campaignController) {
      final List<Item>? campaigns = campaignController.itemCampaignList;
      final bool isLoading = campaigns == null;

      if (!isLoading && campaigns.isEmpty) {
        return const SizedBox();
      }

      final int itemCount = isLoading ? 6 : (campaigns.length > 10 ? 10 : campaigns.length);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: Dimensions.paddingSizeLarge),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            child: TitleWidget(
              title: widget.title ?? 'just_for_you'.tr,
              seeAllUnderline: false,
              onTap: () => Get.toNamed(RouteHelper.getItemCampaignRoute(isJustForYou: true)),
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          SizedBox(
            height: cardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
              itemCount: itemCount,
              separatorBuilder: (context, index) => const SizedBox(width: Dimensions.paddingSizeSmall),
              itemBuilder: (context, index) {
                if (isLoading) {
                  return const _JustForYouShimmerCard(width: cardWidth, height: cardHeight);
                }
                return _JustForYouCard(item: campaigns[index], width: cardWidth, height: cardHeight);
              },
            ),
          ),
        ],
      );
    });
  }
}

class _JustForYouCard extends StatelessWidget {
  final Item item;
  final double width;
  final double height;
  const _JustForYouCard({required this.item, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(Dimensions.radiusLarge);
    final bool hasDiscount = (item.discount ?? 0) > 0;

    return CustomInkWell(
      onTap: () => Get.find<ItemController>().navigateToItemPage(item, context, isCampaign: true),
      child: Container(
        width: width,
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: ProfileTokens.of(context).cardBorder)),
        child: Stack(fit: StackFit.expand, children: [
          // Only the width axis is hinted so BoxFit.cover keeps the photo's aspect ratio.
          CustomImage(image: item.imageFullUrl ?? '', fit: BoxFit.cover, cacheWidth: ImageCacheHelper.pixels(context, width)),

          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xCC000000)], stops: [0.45, 1]),
            ),
          ),

          if (hasDiscount) Positioned(
            top: Dimensions.paddingSizeSmall, left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(Dimensions.radiusDefault)),
              ),
              child: Text(
                '-${item.discount!.toStringAsFixed(item.discount! % 1 == 0 ? 0 : 1)}${item.discountType == 'percent' ? '%' : ''}',
                textDirection: TextDirection.ltr,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: Colors.white),
              ),
            ),
          ),

          Positioned(
            left: Dimensions.paddingSizeSmall, right: Dimensions.paddingSizeSmall, bottom: Dimensions.paddingSizeSmall,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(item.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white)),
              Text(
                PriceConverter.convertPrice(item.price, discount: item.discount, discountType: item.discountType),
                maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white),
              ),
            ]),
          ),

          Get.find<ItemController>().isAvailable(item) ? const SizedBox() : const NotAvailableWidget(),
        ]),
      ),
    );
  }
}

class _JustForYouShimmerCard extends StatelessWidget {
  final double width;
  final double height;
  const _JustForYouShimmerCard({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      duration: const Duration(seconds: 2),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Theme.of(context).disabledColor.withAlpha(60),
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        ),
      ),
    );
  }
}

// SUMMARY
// "Just for You" row on the Food home. Shows personalised dish tiles with the dish name, price and discount over the photo, and opens the dish on tap.
