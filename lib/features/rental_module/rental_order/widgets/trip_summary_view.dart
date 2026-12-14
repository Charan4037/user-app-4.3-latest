import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/provider_contact_buttons.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/distance_converter.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class TripSummaryView extends StatelessWidget {
  final TripDetailsModel tripDetailsModel;
  const TripSummaryView({super.key, required this.tripDetailsModel});

  static const double _iconColumnWidth = 32;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Container(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
        ),
        child: IntrinsicHeight(child: Row(children: [
          Expanded(child: _fact(context, _driveModeLabel(), 'driver_option'.tr)),
          _divider(context),
          Expanded(child: _fact(context, _tripTypeLabel(), 'rent_type'.tr)),
          _divider(context),
          Expanded(child: _fact(context, _durationLabel(), (_isDistanceBased ? 'distance' : 'duration').tr)),
        ])),
      ),
      const SizedBox(height: Dimensions.paddingSizeLarge),

      _row(
        context, Icons.calendar_today_outlined, 'start_date_and_time'.tr,
        DateConverter.tripScheduleLabel(tripDetailsModel.scheduleAt, tripDetailsModel.returnAt),
      ),
      const SizedBox(height: Dimensions.paddingSizeDefault),

      // A self driven car is collected from the provider, so where the trip begins is their
      // location rather than an address the customer picked.
      if(_isSelfDrive)
        _providerRow(context)
      else
        ..._addressRows(context),
    ]);
  }

  bool get _isSelfDrive => tripDetailsModel.drivenBy == 'self';

  Widget _providerRow(BuildContext context) {
    final Provider? provider = tripDetailsModel.provider;
    // A self driven trip starts at the provider, so the trip's own pickup location is their
    // address — the provider record carries no address of its own.
    final String address = tripDetailsModel.pickupLocation?.locationName ?? '';

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipOval(child: CustomImage(image: provider?.logoFullUrl ?? '', height: 44, width: 44, fit: BoxFit.cover)),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          RichText(
            maxLines: 1, overflow: TextOverflow.ellipsis,
            text: TextSpan(children: [
              TextSpan(text: provider?.name ?? '', style: robotoBold.copyWith(
                fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color,
              )),
              TextSpan(text: '  (${'provider'.tr})', style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
              )),
            ]),
          ),
          const SizedBox(height: 2),

          Text(
            address, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
          ),
        ])),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        if(provider != null)
          ProviderContactButtons(provider: provider, tripId: tripDetailsModel.id!),
      ]),
      const SizedBox(height: Dimensions.paddingSizeDefault),

      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? Theme.of(context).disabledColor.withValues(alpha: 0.12) : const Color(0xFFEDF2FE),
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        ),
        child: RichText(text: TextSpan(children: [
          TextSpan(text: '${'note'.tr} : ', style: robotoBold.copyWith(
            fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
          )),
          TextSpan(text: 'pick_up_your_vehicle_at_the_providers_store_location'.tr, style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
          )),
        ])),
      ),
    ]);
  }

  List<Widget> _addressRows(BuildContext context) {
    final String destination = tripDetailsModel.destinationLocation?.locationName ?? '';
    final bool hasDestination = TaxiLocationController.destinationTripTypes.contains(tripDetailsModel.tripType)
        && destination.isNotEmpty;

    return [
      _row(context, Icons.location_on_outlined, 'start_from'.tr, tripDetailsModel.pickupLocation?.locationName ?? ''),

      if(hasDestination) ...[
        Container(
          width: _iconColumnWidth,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
          child: Icon(
            tripDetailsModel.tripType == 'round_way' ? Icons.swap_vert : Icons.arrow_downward,
            size: 18, color: Theme.of(context).disabledColor,
          ),
        ),

        _row(context, Icons.near_me_outlined, 'trip_to'.tr, destination),
      ],
    ];
  }

  Widget _divider(BuildContext context) {
    return VerticalDivider(
      width: 1, thickness: 1, indent: 2, endIndent: 2,
      color: Theme.of(context).disabledColor.withValues(alpha: 0.25),
    );
  }

  Widget _fact(BuildContext context, String value, String label) {
    return Column(children: [
      Text(
        value, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
      ),
      const SizedBox(height: 2),
      Text(label, textAlign: TextAlign.center, style: robotoRegular.copyWith(
        fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
      )),
    ]);
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        height: _iconColumnWidth, width: _iconColumnWidth,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: Icon(icon, size: 16, color: Theme.of(context).disabledColor),
      ),
      const SizedBox(width: Dimensions.paddingSizeSmall),

      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
        const SizedBox(height: 2),

        Text(
          value, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
        ),
      ])),
    ]);
  }

  // Older bookings were placed before the backend named the driving option, and those were all
  // driver driven.
  String _driveModeLabel() => (_isSelfDrive ? 'self_driven' : 'driver_driven').tr;

  String _tripTypeLabel() => TaxiLocationController.tripTypeLabelOf(tripDetailsModel.tripType ?? '');

  // A trip driven to a place is measured by its route, not by a length the customer picked.
  bool get _isDistanceBased {
    final String type = tripDetailsModel.tripType ?? '';
    return TaxiLocationController.destinationTripTypes.contains(type) || type == AppConstants.distanceWise;
  }

  String _durationLabel() {
    final String type = tripDetailsModel.tripType ?? '';
    if(_isDistanceBased) {
      if(tripDetailsModel.distanceLabel != null) {
        return tripDetailsModel.distanceLabel!;
      }
      final String unit = Get.find<SplashController>().configModel?.distanceUnitSuffix ?? 'km';
      final double distance = tripDetailsModel.distance ?? 0;
      return '${DistanceConverter.number(distance)}$unit';
    }

    final double hours = tripDetailsModel.estimatedHours ?? 0;
    final int length = tripDetailsModel.duration ?? (type == 'day_wise' ? (hours / 24).round() : hours.round());
    return '$length ${TaxiLocationController.durationUnitOf(type).tr}';
  }
}

// SUMMARY
// The trip summary section on a booked trip: the driving option, rent type and length it was booked
// for, when it starts and returns, and either the provider it is collected from on a self driven
// trip or the pickup and destination addresses on a driver driven one.
