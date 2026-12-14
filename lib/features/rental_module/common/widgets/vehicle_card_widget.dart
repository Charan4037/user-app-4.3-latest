import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/rental_module/helper/taxi_price_helper.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/store_verified_avatar.dart';
import 'package:sixam_mart/features/rental_module/vehicle_details_screen/rental_vehicle_details_screen.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/new_tag.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/taxi_add_favourite_view.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/vendor/screens/provider_detail_screen.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/string_extension.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class VehicleCardWidget extends StatefulWidget {
  final VehicleModel vehicleModel;
  // Opened from a search, the details screen keeps the trip the customer set up rather than resetting it.
  final bool fromTripSetup;

  // For a list that already knows its provider, in case the vehicle comes without the provider's logo.
  final String? providerLogo;
  const VehicleCardWidget({super.key, required this.vehicleModel, this.fromTripSetup = false, this.providerLogo});

  @override
  State<VehicleCardWidget> createState() => _VehicleCardWidgetState();
}

class _VehicleCardWidgetState extends State<VehicleCardWidget> {
  bool isInfoExpanded = false;

  static const double _roundButtonSize = 24;
  static const Color _actionBlue = Color(0xFF3979E0);
  static const Duration _infoAnimationDuration = Duration(milliseconds: 350);

  @override
  Widget build(BuildContext context) {

    final fare = _fare();
    final double discountPercent = fare.original > fare.price ? (fare.original - fare.price) / fare.original * 100 : 0;

    return Container(
        width: MediaQuery.sizeOf(context).width * 0.70,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        ),
        child: CustomInkWell(
          immediateTap: true,
          onTap: () => Get.to(() => RentalVehicleDetailsScreen(
            vehicleId: widget.vehicleModel.id,
            vehicleModel: widget.vehicleModel,
            fromSelectVehicleScreen: widget.fromTripSetup,
          ), preventDuplicates: false, transition: Transition.cupertino),
          highlightColor: Colors.transparent,
          radius: Dimensions.radiusLarge,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Stack(children: [
              SizedBox(
                width: double.infinity, height: 160,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                  child: CustomImage(
                    image: widget.vehicleModel.thumbnailFullUrl??'', fit: BoxFit.cover,
                    cacheWidth: ImageCacheHelper.pixels(context, MediaQuery.sizeOf(context).width * 0.70),
                    cacheHeight: ImageCacheHelper.pixels(context, 160),
                  ),
                ),
              ),

              Positioned(
                left: Dimensions.paddingSizeSmall, bottom: Dimensions.paddingSizeSmall,
                child: NewTag(isNew: widget.vehicleModel.newTag, fromRental: true),
              ),

              if(discountPercent > 0)
                Positioned(
                  left: Dimensions.paddingSizeSmall, top: Dimensions.paddingSizeSmall,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
                    ),
                    child: Text(
                      '-${discountPercent.toStringAsFixed(discountPercent % 1 < 0.05 || discountPercent % 1 > 0.95 ? 0 : 1)}%',
                      textDirection: TextDirection.ltr,
                      style: robotoMedium.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeOverSmall),
                    ),
                  ),
                ),

              Positioned(
                right: Dimensions.paddingSizeSmall, top: Dimensions.paddingSizeSmall,
                child: Container(
                  height: _roundButtonSize, width: _roundButtonSize,
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
                  child: TaxiAddFavouriteView(
                    favIconSize: 16,
                    vehicle: widget.vehicleModel,
                  ),
                ),
              ),

              Positioned(
                bottom: Dimensions.paddingSizeSmall, right: Dimensions.paddingSizeSmall,
                child: (widget.vehicleModel.vehicleIdentitiesCount ?? 0) > 1 ? AnimatedContainer(
                  height: _roundButtonSize,
                  decoration: BoxDecoration(
                    color: isInfoExpanded ? Theme.of(context).cardColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(_roundButtonSize / 2),
                  ),
                  duration: _infoAnimationDuration,
                  curve: Curves.easeOutCubic,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [

                    // Revealed by width factor rather than a fixed width, so the text is never re-ellipsised mid-animation.
                    ClipRect(child: AnimatedAlign(
                      alignment: Alignment.centerRight,
                      widthFactor: isInfoExpanded ? 1 : 0,
                      duration: _infoAnimationDuration,
                      curve: Curves.easeOutCubic,
                      child: AnimatedOpacity(
                        opacity: isInfoExpanded ? 1 : 0,
                        duration: _infoAnimationDuration,
                        curve: Curves.easeOut,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                          child: Text(
                            '${widget.vehicleModel.vehicleIdentitiesCount!} ${'vehicles_available'.tr}',
                            maxLines: 1, softWrap: false,
                            style: robotoRegular.copyWith(fontSize: 12),
                          ),
                        ),
                      ),
                    )),

                    InkWell(
                      highlightColor: Colors.transparent,
                      onTap: () {
                        setState(() {
                          isInfoExpanded = !isInfoExpanded;
                        });
                      },
                      child: Container(
                        height: _roundButtonSize, width: _roundButtonSize,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(color: _actionBlue, shape: BoxShape.circle),
                        child: const Icon(Icons.info, size: 14, color: Colors.white),
                      ),
                    ),
                  ]),
                ) : const SizedBox(),
              ),

            ]),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(
                    child: CustomInkWell(
                      onTap: (){
                        Get.to(()=> ProviderDetailScreen(vendorId: widget.vehicleModel.providerId));
                      },
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(children: [
                        StoreVerifiedAvatar(
                          imageUrl: (widget.vehicleModel.provider?.logoFullUrl ?? '').isNotEmpty ? widget.vehicleModel.provider!.logoFullUrl : widget.providerLogo,
                          isVerified: widget.vehicleModel.verifiedSeller == 1,
                          size: 16,
                        ),
                        const SizedBox(width: 4),

                        Flexible(
                          child: Text(
                            '${widget.vehicleModel.provider?.name}',
                            style: robotoMedium.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall),
                            textAlign: TextAlign.left, maxLines: 1, overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ]),
                    ),
                  ),
                  if((widget.vehicleModel.avgRating ?? 0) > 0)
                    Row(children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 2),
                      Text('${widget.vehicleModel.avgRating?.toStringAsFixed(1)}', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
                    ]),
                ]),
                const SizedBox(height: 2),

                Text(
                  '${widget.vehicleModel.name}',
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                  textAlign: TextAlign.left, maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(mainAxisAlignment: MainAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    _SpecItem(image: Images.taxiSeatIcon, text: '${widget.vehicleModel.seatingCapacity} ${"seats".tr}'),
                    const SizedBox(width: Dimensions.paddingSizeDefault),

                    _SpecItem(image: Images.taxiACIcon, text: widget.vehicleModel.airCondition ?? false ? 'ac'.tr : 'non_ac'.tr),
                    const SizedBox(width: Dimensions.paddingSizeDefault),

                    _SpecItem(image: Images.taxiAutomaticIcon, text: '${widget.vehicleModel.transmissionType?.toTitleCase() ?? widget.vehicleModel.type?.toTitleCase()}'),
                    if((widget.vehicleModel.bagCapacity ?? 0) > 0) ...[
                      const SizedBox(width: Dimensions.paddingSizeDefault),
                      _SpecItem(image: Images.shoppingBagIcon, text: '${widget.vehicleModel.bagCapacity} ${'bag'.tr}'),
                    ],
                  ]),
                ),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                Text(fare.label, style: robotoRegular.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall)),
                const SizedBox(height: 2),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(PriceConverter.convertPrice(fare.price, forTaxi: true), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
                  if(discountPercent > 0) ...[
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        PriceConverter.convertPrice(fare.original, forTaxi: true),
                        style: robotoRegular.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall, decoration: TextDecoration.lineThrough),
                      ),
                    ),
                  ],
                ]),
              ]),
            ),
          ]),
        )
    );
  }

  // From a search the card quotes the searched option and type; the server's start_from is the
  // cheapest rate across every type, which is only right where no trip was chosen.
  ({double price, double original, String label}) _fare() {
    if(widget.fromTripSetup) {
      final TaxiLocationController locationController = Get.find<TaxiLocationController>();
      final String tripType = locationController.tripType;
      final TripTypePrice? rate = widget.vehicleModel.pricing?.of(locationController.isSelfDrive)?.rateOf(tripType);
      if(rate?.price != null) {
        return (price: rate!.discountedPrice ?? rate.price!, original: rate.price!, label: '${'fare_per'.tr} ${_unitOf(tripType)}');
      }
    }
    final fare = TaxiPriceHelper.startFare(widget.vehicleModel);
    return (price: fare.price, original: fare.original, label: 'start_from'.tr);
  }

  String _unitOf(String tripType) {
    switch(tripType) {
      case 'hourly': return 'hour'.tr;
      case 'day_wise': return 'day'.tr;
      case 'monthly': return 'month'.tr;
      default: return TaxiLocationController.distanceUnitLabel;
    }
  }
}

class _SpecItem extends StatelessWidget {
  final String image;
  final String text;

  const _SpecItem({required this.image, required this.text});

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).disabledColor;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Image.asset(image, height: 12, width: 12, color: color),
      const SizedBox(width: Dimensions.paddingSizeExtraSmall),

      Text(text, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: color)),
    ]);
  }
}

// SUMMARY
// Vehicle card used in rental lists. Shows the image, provider, rating, name, the seats, cooling,
// transmission and luggage it carries, and the price: the searched option's rate for the searched trip
// type when opened from a search, otherwise the lowest rate bookable, with the original struck through
// when discounted.
