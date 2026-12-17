import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/bogo_offer/controllers/bogo_offer_controller.dart';
import 'package:sixam_mart/features/bogo_offer/domain/models/bogo_offer_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class BogoOfferCardWidget extends StatelessWidget {
  final bool bordered;

  /// Overrides the default destination — the store screen opens that store's own offers
  /// rather than the module-wide list.
  final VoidCallback? onTap;

  const BogoOfferCardWidget({super.key, this.bordered = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BogoOfferController>(builder: (bogoOfferController) {
      final BogoHomeModel? bogoHome = bogoOfferController.bogoHomeModel;
      if(bogoHome?.isLive != true) {
        return const SizedBox.shrink();
      }

      final String title = 'hurry_up_bogo_offer_is_live'.tr;
      final String description = 'buy_more_and_enjoy_exclusive_free_items'.tr;
      final ProfileTokens tokens = ProfileTokens.of(context);
      final Color foreground = bordered ? tokens.text : Colors.white;

      return Padding(
        padding: const EdgeInsets.fromLTRB(
          Dimensions.paddingSizeDefault, 0, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault,
        ),
        child: CustomInkWell(
          onTap: onTap ?? () => Get.toNamed(RouteHelper.getBogoOfferRoute(moduleId: Get.find<SplashController>().module?.id)),
          radius: Dimensions.radiusLarge,
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault - 2),
            decoration: BoxDecoration(
              gradient: bordered ? null : LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [tokens.headerColor, Color.lerp(tokens.headerColor, Colors.black, 0.3)!]),
              border: bordered ? Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.3)) : null,
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            ),
            child: Row(children: [
              Container(
                height: 48, width: 48,
                decoration: BoxDecoration(color: bordered ? Theme.of(context).primaryColor.withValues(alpha: 0.1) : Colors.white, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const CustomAssetImageWidget(Images.bogoOfferIcon, height: 30, width: 30),
              ),
              const SizedBox(width: Dimensions.paddingSizeDefault),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: foreground)),
                    const SizedBox(height: 2),
                    Text(description, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: foreground.withValues(alpha: 0.85))),
                  ],
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              Container(
                height: 32, width: 32,
                decoration: BoxDecoration(color: foreground.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: Icon(Icons.arrow_forward_rounded, color: foreground, size: 18),
              ),
            ]),
          ),
        ),
      );
    });
  }
}

// SUMMARY
// BOGO offer banner shown on the module homes and store pages while a buy-one-get-one offer is live. A brand gradient (or outlined on the store page) with a round icon, title and arrow that opens the offers.
