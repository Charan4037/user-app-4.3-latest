import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/provider_contact_buttons.dart';
import 'package:sixam_mart/features/rental_module/vendor/screens/provider_detail_screen.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/util/styles.dart';
class ProviderView extends StatelessWidget {
  final Provider provider;
  final int tripId;
  const ProviderView({super.key, required this.provider, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return CustomInkWell(
      onTap: ()=> Get.to(()=> ProviderDetailScreen(vendorId: provider.id)),
      child: Container(
         padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            color: Theme.of(context).disabledColor.withValues(alpha: 0.08),
          ),
        child: Row(spacing: Dimensions.paddingSizeSmall, children: [
            
          SizedBox(
            height: 42, width: 42,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              // 42x42 logo — see deliveryman_view: bound the decode, one axis only.
              child: CustomImage(image: provider.logoFullUrl??'', cacheWidth: ImageCacheHelper.pixels(context, 42)),
            ),
          ),
            
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Dimensions.paddingSizeExtraSmall, children: [
              Row(
                children: [
                  Flexible(child: Text('${provider.name}', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault), maxLines: 1, overflow: TextOverflow.ellipsis,)),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                  provider.verifiedSeller == 1 ? Image.asset(Images.verifiedBadge, width: 16, height: 16) : const SizedBox.shrink(),
                ],
              ),
              Row(children: [
                const Icon(Icons.star, color: Colors.orange, size: 18,),
                Text('${provider.avgRating?.toStringAsFixed(1)}', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                Text('(${provider.ratingCount}+)', style: robotoRegular.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall)),
              ]),
            ]),
          ),

          ProviderContactButtons(provider: provider, tripId: tripId),
        ]),
      ),
    );
  }
}

// SUMMARY
// The provider row inside a trip's vehicle info: logo, name, verified badge and rating, with the
// call and chat buttons beside them, opening the provider's page when tapped.
