part of '../rental_vehicle_details_screen.dart';

class _TripInfoSheet extends StatelessWidget {
  const _TripInfoSheet({required this.vehicle, required this.quantity, required this.onContinue});

  final VehicleModel vehicle;
  final int quantity;
  final Future<void> Function() onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).top,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: GetBuilder<TaxiLocationController>(builder: (locationController) {
        final bool needsDestination = TaxiLocationController.destinationTripTypes.contains(locationController.tripType);

        return Column(children: [
          // The sheet route strips the top inset, so the status bar height is read from the view.
          SizedBox(height: MediaQueryData.fromView(View.of(context)).padding.top),

          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: Row(children: [
              Expanded(child: Text('trip_info'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge))),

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
          ),
          Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),

          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              _driveMode(context, locationController),
              const SizedBox(height: Dimensions.paddingSizeExtraLarge),

              _pickupRow(context, locationController, needsDestination),
              _divider(context),

              _tripTypeRow(context, locationController, needsDestination),
              _divider(context),

              _scheduleRow(context, locationController),
            ]),
          )),

          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [
              // The duration and destination are set here, so this is where the trip first totals up.
              _TripTotalView(vehicle: vehicle, quantity: quantity, locationController: locationController),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              _CheckoutButton(onContinue: onContinue),
            ])),
          ),
        ]);
      }),
    );
  }

  // The flow was already chosen on the details screen, so this states it rather than reopening it.
  Widget _driveMode(BuildContext context, TaxiLocationController locationController) {
    final List<bool> flows = <bool>[false, true].where((bool selfDrive) =>
        _TripSetupSummary.offersFlow(vehicle, selfDrive)
            && (!selfDrive || TaxiLocationController.isSelfDriveBookable)).toList();

    // A vehicle that offers only one flow settles it, whatever was selected before reaching here.
    final bool selfDrive = flows.length == 1 ? flows.first : locationController.isSelfDrive;

    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Row(children: [
        Image.asset(selfDrive ? Images.selfDrivenIcon : Images.driverDrivenIcon, height: 28, width: 28),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text((selfDrive ? 'self_driven' : 'driver_driven').tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
          const SizedBox(height: 2),
          Text(
            (selfDrive ? 'drive_the_vehicle_yourself' : 'rent_a_vehicle_with_a_professional_driver').tr,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
          ),
        ])),
      ]),
    );
  }

  Widget _divider(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
      child: Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
    );
  }

  Widget _pickupRow(BuildContext context, TaxiLocationController locationController, bool needsDestination) {
    final AddressModel? pickup = locationController.fromAddress;
    // Everything picked on the map is typed 'other', which is not worth a label of its own.
    final String? type = pickup?.addressType;
    final bool showType = type != null && type.isNotEmpty && !type.startsWith('other');

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('pickup_location'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
        const SizedBox(height: 2),

        RichText(text: TextSpan(children: [
          if(showType)
            TextSpan(text: '${type.tr} : ', style: robotoBold.copyWith(
              fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
            )),
          TextSpan(
            text: pickup?.address ?? 'set_pickup_location'.tr,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: pickup == null ? Theme.of(context).primaryColor : Theme.of(context).disabledColor,
            ),
          ),
        ])),
      ])),

      _editIcon(context, () => Get.to(() => RentalSetLocationScreen(showDestination: needsDestination))
          ?.then((_) => locationController.ensureTripRouteMetrics())),
    ]);
  }

  Widget _tripTypeRow(BuildContext context, TaxiLocationController locationController, bool needsDestination) {
    final String tripType = locationController.tripType;
    final TripTypePrice? rate = vehicle.pricing?.of(locationController.isSelfDrive)?.rateOf(tripType);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        (_TripSetupSummary._tripTypeLabels[tripType] ?? tripType).tr,
        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
      ),
      const SizedBox(height: 2),

      Text(
        rate == null ? '' : '${'fare_per'.tr} ${_unitWord(context, tripType)}',
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
      ),

      // A trip measured in time is as long as the customer makes it; one driven to a place is not.
      if(!needsDestination) ...[
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Row(children: [
          Text('trip_time'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
          Text(' *', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).colorScheme.error)),
        ]),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        TripDurationStepper(
          duration: locationController.tripDuration,
          unitLabel: TaxiLocationController.durationUnitOf(tripType),
          onChanged: locationController.setTripDuration,
        ),
      ],

      if(needsDestination) ...[
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Row(children: [
          Text('destination'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
          Text(' *', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).colorScheme.error)),
        ]),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        CustomInkWell(
          onTap: () => Get.to(() => const RentalSetLocationScreen(showDestination: true, editDestination: true))
              ?.then((_) => locationController.ensureTripRouteMetrics()),
          radius: Dimensions.radiusDefault,
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
            ),
            child: Row(children: [
              Expanded(child: Text(
                locationController.toAddress?.address ?? 'add_destination'.tr,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: locationController.toAddress == null
                      ? Theme.of(context).primaryColor : Theme.of(context).textTheme.bodyLarge?.color,
                ),
              )),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              Icon(Icons.near_me_outlined, size: 20, color: Theme.of(context).textTheme.bodyLarge?.color),
            ]),
          ),
        ),
      ],
    ]);
  }

  Widget _scheduleRow(BuildContext context, TaxiLocationController locationController) {
    final bool isRoundTrip = locationController.tripType == 'round_way';

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          (isRoundTrip ? 'start_and_return_date_and_time' : 'start_date_and_time').tr,
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
        ),
        const SizedBox(height: 2),

        Text(
          locationController.tripScheduleLabel ?? 'select_date_and_time'.tr,
          style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: locationController.tripScheduleLabel == null
                ? Theme.of(context).primaryColor : Theme.of(context).disabledColor,
          ),
        ),
      ])),

      _editIcon(context, () => Get.bottomSheet(
        RentalDateTimePickerSheet(
          fromCart: false, isRoundTrip: isRoundTrip,
          instantStartOnly: !Get.find<TaxiVendorController>().isScheduleAllowed(vehicle.providerId),
        ),
        backgroundColor: Colors.transparent, isScrollControlled: true,
      )),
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

  String _unitWord(BuildContext context, String tripType) {
    if(tripType == 'day_wise') {
      return 'day'.tr;
    }
    if(tripType == 'monthly') {
      return 'month'.tr;
    }
    if(TaxiLocationController.destinationTripTypes.contains(tripType)) {
      return DistanceConverter.unitName;
    }
    return 'hour'.tr;
  }
}

class _CheckoutButton extends StatefulWidget {
  const _CheckoutButton({required this.onContinue});

  final Future<void> Function() onContinue;

  @override
  State<_CheckoutButton> createState() => _CheckoutButtonState();
}

class _CheckoutButtonState extends State<_CheckoutButton> {
  // Checkout measures the route before it reaches the cart, and only the cart reports loading of
  // its own, so the button holds its own while the whole run is in flight.
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxiCartController>(builder: (cartController) {
      final bool loading = _busy || cartController.isLoading;
      return CustomButton(
        buttonText: 'continue_to_checkout'.tr,
        radius: Dimensions.radiusDefault,
        isLoading: loading,
        onPressed: loading ? null : _continue,
      );
    });
  }

  Future<void> _continue() async {
    final String? error = Get.find<TaxiLocationController>().tripSetupError;
    if(error != null) {
      showCustomSnackBar(error.tr);
      return;
    }
    setState(() => _busy = true);
    await widget.onContinue();
    // A booking that went through has already left this sheet behind.
    if(mounted) {
      setState(() => _busy = false);
    }
  }
}

// SUMMARY
// The trip the customer is about to book, shown in full before checkout: the driving option, the
// pickup, the trip type with its destination, and when it starts and returns — each changeable
// from here, and checked before the vehicle goes into the cart.
