part of '../rental_vehicle_details_screen.dart';

class _TripSetupSummary extends StatelessWidget {
  const _TripSetupSummary({required this.vehicle});

  final VehicleModel vehicle;

  // The wording each type the API names is shown under on this screen.
  static const Map<String, String> _tripTypeLabels = {
    'hourly': 'hour_wise', 'day_wise': 'day_wise', 'monthly': 'month_wise',
    'one_way': 'one_way', 'round_way': 'round_way',
  };

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxiLocationController>(builder: (locationController) {
      final bool isSelfDrive = locationController.isSelfDrive;

      return Container(
        margin: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, Dimensions.paddingSizeLarge, Dimensions.paddingSizeDefault, 0),
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('trip_type'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          _boxed(context, child: _driveModeRow(context, isSelfDrive)),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          _boxed(context, child: _tripTypeRow(context, locationController)),
        ]),
      );
    });
  }

  Widget _boxed(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
      ),
      child: child,
    );
  }

  // Stated, not offered: arriving from a search the driving option is already settled by it.
  Widget _driveModeRow(BuildContext context, bool isSelfDrive) {
    return Row(children: [
      Image.asset(isSelfDrive ? Images.selfDrivenIcon : Images.driverDrivenIcon, height: 28, width: 28),
      const SizedBox(width: Dimensions.paddingSizeSmall),

      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text((isSelfDrive ? 'self_driven' : 'driver_driven').tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
        const SizedBox(height: 2),
        Text(
          (isSelfDrive ? 'drive_the_vehicle_yourself' : 'rent_a_vehicle_with_a_professional_driver').tr,
          maxLines: 2, overflow: TextOverflow.ellipsis,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
        ),
      ])),
    ]);
  }

  Widget _tripTypeRow(BuildContext context, TaxiLocationController locationController) {
    final String tripType = locationController.tripType;
    final bool isDurationTrip = !TaxiLocationController.destinationTripTypes.contains(tripType);
    final String typeLabel = '${(_tripTypeLabels[tripType] ?? tripType).tr} ${'trip'.tr}';

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(typeLabel, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),

        // Only a trip measured in time has a length to change here; a distance trip is set by its route.
        if(isDurationTrip)
          _editIcon(context, () => Get.bottomSheet(
            _TripDurationSheet(title: typeLabel, tripType: tripType),
            backgroundColor: Colors.transparent, isScrollControlled: true,
          )),
      ]),
      const SizedBox(height: Dimensions.paddingSizeDefault),

      IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: _fact(context, 'total_fare'.tr, _fareLabel(locationController))),

        VerticalDivider(width: Dimensions.paddingSizeLarge, color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),

        Expanded(child: isDurationTrip
            ? _fact(context, 'duration'.tr, _durationLabel(locationController))
            : _fact(context, 'distance'.tr, _distanceLabel(locationController))),
      ])),
    ]);
  }

  Widget _fact(BuildContext context, String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor)),
      const SizedBox(height: 2),
      Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
    ]);
  }

  Widget _editIcon(BuildContext context, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
        child: Icon(Icons.edit_outlined, size: 20, color: Theme.of(context).primaryColor),
      ),
    );
  }

  String _fareLabel(TaxiLocationController locationController) {
    return PriceConverter.convertPrice(tripFare(vehicle, locationController), forTaxi: true);
  }

  // What one of these costs for the trip as set up, before and after its discount. Until its route
  // is measured, a distance trip shows its rate per unit rather than nothing.
  static ({double cost, double discount}) tripFareParts(VehicleModel vehicle, TaxiLocationController locationController) {
    final String tripType = locationController.tripType;
    final bool isDistanceTrip = TaxiLocationController.destinationTripTypes.contains(tripType);
    final double? distance = locationController.chargedDistance;
    return TaxiPriceHelper.vehicleFare(
      vehicle: vehicle, isSelfDrive: locationController.isSelfDrive, tripType: tripType,
      units: isDistanceTrip ? (distance == null ? 1 : DistanceConverter.fromKilometres(distance)) : locationController.tripDuration.toDouble(),
      stayDays: TaxiPriceHelper.stayDaysBetween(locationController.finalTripDateTime ?? DateTime.now(), locationController.returnTripDateTime),
    );
  }

  static double tripFare(VehicleModel vehicle, TaxiLocationController locationController) {
    final fare = tripFareParts(vehicle, locationController);
    return fare.cost - fare.discount;
  }

  String _durationLabel(TaxiLocationController locationController) {
    return '${locationController.tripDuration} ${TaxiLocationController.durationUnitOf(locationController.tripType).tr}';
  }

  String _distanceLabel(TaxiLocationController locationController) {
    final double? distance = locationController.chargedDistance;
    if(distance == null) {
      return '--';
    }
    return '${DistanceConverter.number(DistanceConverter.fromKilometres(distance))} ${TaxiLocationController.distanceUnitLabel}';
  }

  static bool offersFlow(VehicleModel vehicle, bool selfDrive) {
    return ((selfDrive ? vehicle.selfDrivenStatus : vehicle.driverDrivenStatus) ?? 0) == 1;
  }
}

class _TripDurationSheet extends StatefulWidget {
  const _TripDurationSheet({required this.title, required this.tripType});

  final String title;
  final String tripType;

  @override
  State<_TripDurationSheet> createState() => _TripDurationSheetState();
}

class _TripDurationSheetState extends State<_TripDurationSheet> {
  late int _duration = Get.find<TaxiLocationController>().tripDuration;

  @override
  Widget build(BuildContext context) {
    final String unit = TaxiLocationController.durationUnitOf(widget.tripType);

    return _SetupSheet(
      title: widget.title,
      subtitle: '${'your_trip_fare_will_be_calculated_based_on_per'.tr} ${_singular(unit).tr}',
      buttonText: 'confirm_trip_type'.tr,
      onConfirm: () {
        Get.back();
        Get.find<TaxiLocationController>().setTripDuration(_duration);
      },
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('trip_duration'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
          Text(' *', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).colorScheme.error)),
        ]),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        TripDurationStepper(
          duration: _duration,
          unitLabel: unit,
          onChanged: (int duration) => setState(() => _duration = duration),
        ),
      ]),
    );
  }

  // The rate is quoted against one of them, so the sentence reads 'per hour', not 'per hours'.
  String _singular(String unit) => unit == 'days' ? 'day' : unit == 'months' ? 'month' : 'hour';
}

class _SetupSheet extends StatelessWidget {
  const _SetupSheet({
    required this.title, required this.subtitle, required this.buttonText,
    required this.onConfirm, required this.child,
  });

  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onConfirm;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
            const SizedBox(height: 2),
            Text(subtitle, style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor,
            )),
          ])),

          InkWell(
            onTap: () => Get.back(),
            customBorder: const CircleBorder(),
            child: Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
          ),
        ]),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        child,
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        CustomButton(buttonText: buttonText, radius: Dimensions.radiusDefault, onPressed: onConfirm),
      ])),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22, width: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).disabledColor.withValues(alpha: 0.4),
          width: 2,
        ),
      ),
      child: isSelected ? Center(child: Container(
        height: 12, width: 12,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).primaryColor),
      )) : null,
    );
  }
}

// SUMMARY
// The trip the customer already set up, shown on the vehicle details screen reached from a search:
// the driving option it was searched under, stated rather than offered, and the trip type with its
// fare and its duration or route distance, changed from its own sheet that only confirms on the
// customer's word.
