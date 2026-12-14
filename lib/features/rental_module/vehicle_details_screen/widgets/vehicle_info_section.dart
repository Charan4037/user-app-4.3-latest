part of '../rental_vehicle_details_screen.dart';

class _VehicleInfoSection extends StatelessWidget {
  const _VehicleInfoSection({required this.vehicle, required this.totalVehicles});

  final VehicleModel vehicle;
  final int totalVehicles;

  // The ratings open in their own sheet, so the row only invites the tap when there is one to read.
  Widget _ratingRow(BuildContext context) {
    final int totalReviews = vehicle.totalReviews ?? vehicle.provider?.ratingCount ?? 0;
    final double avgRating = vehicle.avgRating ?? vehicle.provider?.avgRating ?? 0;
    final bool hasReviews = totalReviews > 0;

    return InkWell(
      onTap: hasReviews ? () => Get.bottomSheet(
        _ReviewsSheet(vehicle: vehicle),
        backgroundColor: Colors.transparent, isScrollControlled: true,
      ) : null,
      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.star, color: Colors.amber, size: 18),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),

        Text(
          '${avgRating.toStringAsFixed(1)} ($totalReviews+ ${'reviews'.tr})',
          style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: hasReviews ? Theme.of(context).primaryColor : Theme.of(context).disabledColor,
          ),
        ),

        if(hasReviews) Icon(Icons.chevron_right, size: 18, color: Theme.of(context).primaryColor),
      ]),
    );
  }

  Widget _discountTag(BuildContext context, double discount, String discountType) {
    final String amount = discountType == 'percent'
        ? '${discount == discount.roundToDouble() ? discount.toStringAsFixed(0) : discount.toStringAsFixed(1)}%'
        : PriceConverter.convertPrice(discount, forTaxi: true);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.local_offer_outlined, size: 14, color: Theme.of(context).colorScheme.error),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),

        Text(
          '$amount ${'off'.tr}', textDirection: TextDirection.ltr,
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).colorScheme.error),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).cardColor,
      padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge, Dimensions.paddingSizeDefault),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(vehicle.name??'', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge), maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

        _ratingRow(context),

        // The discount belongs to the driving option, so it follows the toggle rather than the vehicle.
        GetBuilder<TaxiLocationController>(builder: (locationController) {
          final FlowPricing? pricing = vehicle.pricing?.of(locationController.isSelfDrive);
          final double discount = pricing?.discount ?? 0;
          if(discount <= 0 || pricing?.discountType == null) {
            return const SizedBox();
          }
          return Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
            child: _discountTag(context, discount, pricing!.discountType!),
          );
        }),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Text(
          vehicle.description??'',
          textAlign: TextAlign.start,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.55)),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Container(
          width: double.infinity,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          ),
          child: Text('$totalVehicles ${'same_vehicles_available'.tr}', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
        ),
      ]),
    );
  }
}