part of '../rental_vehicle_details_screen.dart';

class _TripTotalView extends StatelessWidget {
  const _TripTotalView({required this.vehicle, required this.quantity, required this.locationController});

  final VehicleModel vehicle;
  final int quantity;
  final TaxiLocationController locationController;

  @override
  Widget build(BuildContext context) {
    final fare = _TripSetupSummary.tripFareParts(vehicle, locationController);

    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(
        // The fare is shown as the platform prices it; tax is only worked out once the trip is in the cart.
        Get.find<SplashController>().configModel?.systemTaxIncludeStatus == 1 ? '${'total'.tr} ${'inc_vat_tax'.tr}' : 'total'.tr,
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
      ),

      Row(mainAxisSize: MainAxisSize.min, children: [
        if(fare.discount > 0) ...[
          Text(
            PriceConverter.convertPrice(fare.cost * quantity, forTaxi: true),
            textDirection: TextDirection.ltr,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor,
              decoration: TextDecoration.lineThrough, decorationColor: Theme.of(context).disabledColor,
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        ],

        Text(
          PriceConverter.convertPrice((fare.cost - fare.discount) * quantity, forTaxi: true),
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
        ),
      ]),
    ]);
  }
}

// SUMMARY
// The total line for a rental booking: what the chosen vehicles come to for the trip as it is set
// up, marked as including or excluding VAT/tax as the platform prices it, with the undiscounted total
// struck through beside it when a discount applies.
