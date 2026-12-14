import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/rental_module/helper/taxi_price_helper.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart_model.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RentalCheckoutVehicleCard extends StatelessWidget {
  final Carts cart;
  final UserData userData;
  final bool isSelfDrive;
  const RentalCheckoutVehicleCard({super.key, required this.cart, required this.userData, required this.isSelfDrive});

  @override
  Widget build(BuildContext context) {
    final vehicle = cart.vehicle;
    final rate = TaxiPriceHelper.unitRate(cart, userData, isSelfDrive: isSelfDrive);
    final double priceBase = rate.price;
    final double finalPrice = rate.discountedPrice;
    final String fareUnit = TaxiPriceHelper.fareUnitOf(userData.rentalType);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Expanded(
        child: Row(children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
              child: CustomImage(
                image: vehicle?.thumbnailFullUrl ?? '',
                width: 70, height: 50, fit: BoxFit.cover,
                cacheHeight: ImageCacheHelper.pixels(context, 50),
                cacheWidth: ImageCacheHelper.pixels(context, 70),
              ),
            ),
          ),
          const SizedBox(width: 8),

          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                vehicle?.name ?? '',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
              ),
              const SizedBox(height: 6),
              // The rate and what it was before it are one reading, so a narrow card breaks between
              // them rather than squeezing either.
              Wrap(spacing: 4, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                    PriceConverter.convertPrice(finalPrice, forTaxi: true),
                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                  ),
                  Text(
                    ' /$fareUnit',
                    style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                  ),
                ]),

                if (priceBase > finalPrice)
                  Text(
                    PriceConverter.convertPrice(priceBase, forTaxi: true),
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).disabledColor,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: Theme.of(context).disabledColor,
                    ),
                  ),
              ]),
            ]),
          ),
        ]),
      ),
      const SizedBox(width: 8),

      Container(
        height: 24,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).disabledColor.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
        ),
        child: Text.rich(TextSpan(children: [
          TextSpan(text: '${'qty'.tr} : ', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
          TextSpan(text: '${cart.quantity}', style: robotoSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall)),
        ])),
      ),
    ]);
  }
}

// SUMMARY
// One vehicle line on the rental checkout: its image, name, the rate for the booked trip type in the
// booked driving option (with the original struck through when discounted) and the quantity.
