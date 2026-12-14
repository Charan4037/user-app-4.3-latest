part of '../rental_vehicle_details_screen.dart';

class _TripTypeSection extends StatefulWidget {
  const _TripTypeSection({
    required this.vehicle, required this.tripTypeChosen, required this.onTripTypeChosen, required this.pulseListenable,
  });

  final VehicleModel vehicle;
  final bool tripTypeChosen;
  final ValueChanged<bool> onTripTypeChosen;
  final ValueListenable<int> pulseListenable;

  @override
  State<_TripTypeSection> createState() => _TripTypeSectionState();
}

class _TripTypeSectionState extends State<_TripTypeSection> with SingleTickerProviderStateMixin {
  bool _expanded = true;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200), value: 1.0);
    _pulseAnimation = CurvedAnimation(parent: _pulseController, curve: Curves.easeOutCubic);
    widget.pulseListenable.addListener(_runPulse);
  }

  void _runPulse() {
    if (!mounted) return;
    if (!_expanded) setState(() => _expanded = true);
    _pulseController.forward(from: 0.0);
  }

  @override
  void dispose() {
    widget.pulseListenable.removeListener(_runPulse);
    _pulseController.dispose();
    super.dispose();
  }

  String _unitWord(String tripType) {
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

  // Which of the two flows this vehicle can actually be booked through.
  List<bool> _offeredFlows() {
    return <bool>[false, true].where((bool selfDrive) =>
        _TripSetupSummary.offersFlow(widget.vehicle, selfDrive)
            && (!selfDrive || TaxiLocationController.isSelfDriveBookable)).toList();
  }

  // Moving to another type starts its own setup: where the trip goes and when it runs were answered
  // for the type being left, so they are asked again rather than carried over. Re-picking the type
  // already chosen changes nothing, and keeps what was entered for it.
  void _selectType(TaxiLocationController locationController, String tripType) {
    if(tripType != locationController.tripType) {
      locationController.resetTripSetup(willUpdate: false);
    }
    locationController.selectTripType(tripType);
    locationController.syncTripDurationFields();
    widget.onTripTypeChosen(true);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxiLocationController>(builder: (locationController) {
      final List<TripTypePrice> offered = _offeredTypes(locationController.isSelfDrive);
      if(offered.isEmpty && !TaxiLocationController.isSelfDriveBookable) {
        return const SizedBox();
      }

      // A type one flow offers may not exist in the other. A choice that has dropped off the list
      // stops counting as chosen, so the booking button asks for one again instead of carrying a
      // type this vehicle cannot be booked for.
      // With one flow there is nothing to choose, so it is the one the trip is set up with.
      final List<bool> flows = _offeredFlows();
      if(flows.length == 1 && locationController.isSelfDrive != flows.first) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if(mounted) {
            locationController.setSelfDrive(flows.first);
          }
        });
      }

      final bool stillOffered = offered.any((TripTypePrice type) => type.tripType == locationController.tripType);
      if(widget.tripTypeChosen && !stillOffered) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if(mounted) {
            widget.onTripTypeChosen(false);
          }
        });
      }

      return AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          final double intensity = (1 - _pulseAnimation.value).clamp(0.0, 1.0);
          return Container(
            margin: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, Dimensions.paddingSizeLarge, Dimensions.paddingSizeDefault, 0),
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
              border: Border.all(
                color: Theme.of(context).colorScheme.error.withValues(alpha: intensity),
                width: intensity * 2,
                style: intensity > 0.01 ? BorderStyle.solid : BorderStyle.none,
              ),
            ),
            child: child,
          );
        },
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('trip_type'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),

            if(!widget.tripTypeChosen) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
                ),
                child: Text('required'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).colorScheme.error)),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
            ],

            _SmallCircleIcon(
              icon: _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              onTap: () => setState(() => _expanded = !_expanded),
            ),
          ]),

          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: !_expanded ? const SizedBox(width: double.infinity)
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SizedBox(height: Dimensions.paddingSizeDefault),

                    _driveModes(context, locationController),
                    const SizedBox(height: Dimensions.paddingSizeDefault),

                    _typeCards(context, locationController, offered),
                  ]),
          ),
        ]),
      );
    });
  }

  Widget _driveModes(BuildContext context, TaxiLocationController locationController) {
    final List<bool> flows = _offeredFlows();
    // Only the flow on offer is listed when it is the only one; the other is not a choice to make.
    final List<bool> modes = flows.length == 1 ? flows : <bool>[false, true];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
      ),
      child: Column(children: modes.map((bool selfDrive) {
        final bool isOffered = _TripSetupSummary.offersFlow(widget.vehicle, selfDrive)
            && (!selfDrive || TaxiLocationController.isSelfDriveBookable);
        final bool isSelected = selfDrive == locationController.isSelfDrive;

        return Opacity(
          opacity: isOffered ? 1 : 0.5,
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? Theme.of(context).disabledColor.withValues(alpha: 0.07) : Colors.transparent,
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            ),
            child: CustomInkWell(
              // Switching who drives starts the setup over too; setSelfDrive rebuilds for both.
              onTap: isOffered && !isSelected ? () {
                locationController.resetTripSetup(willUpdate: false);
                locationController.setSelfDrive(selfDrive);
              } : null,
              radius: Dimensions.radiusDefault,
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Row(children: [
                Image.asset(selfDrive ? Images.selfDrivenIcon : Images.driverDrivenIcon, height: 28, width: 28),
                const SizedBox(width: Dimensions.paddingSizeSmall),

                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text((selfDrive ? 'self_driven' : 'driver_driven').tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
                  const SizedBox(height: 2),
                  Text(
                    isOffered
                        ? (selfDrive ? 'drive_the_vehicle_yourself' : 'rent_a_vehicle_with_a_professional_driver').tr
                        : 'not_available_for_this_vehicle'.tr,
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: isOffered ? Theme.of(context).disabledColor : Theme.of(context).colorScheme.error,
                    ),
                  ),
                ])),

                if(isOffered) _RadioDot(isSelected: isSelected),
              ]),
            ),
          ),
        );
      }).toList()),
    );
  }

  Widget _typeCards(BuildContext context, TaxiLocationController locationController, List<TripTypePrice> offered) {
    if(offered.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
        child: Text(
          'not_available_for_this_vehicle'.tr,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
        ),
      );
    }

    return SizedBox(
      // Room for a discounted price that needs a second line; the fare sits at the foot either way.
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: offered.length,
        separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeSmall),
        itemBuilder: (_, int index) => _typeCard(context, locationController, offered[index]),
      ),
    );
  }

  Widget _typeCard(BuildContext context, TaxiLocationController locationController, TripTypePrice type) {
    final bool isSelected = widget.tripTypeChosen && locationController.tripType == type.tripType;
    final String label = _TripSetupSummary._tripTypeLabels[type.tripType] ?? type.tripType!;

    return CustomInkWell(
      onTap: () => _selectType(locationController, type.tripType!),
      radius: Dimensions.radiusDefault,
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).disabledColor.withValues(alpha: 0.07) : Colors.transparent,
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(
            color: isSelected ? Colors.transparent : Theme.of(context).disabledColor.withValues(alpha: 0.2),
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(
              label.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
            )),

            if(isSelected)
              Container(
                height: 22, width: 22,
                decoration: BoxDecoration(color: Theme.of(context).primaryColor, shape: BoxShape.circle),
                child: const Icon(Icons.check, size: 14, color: Colors.white),
              ),
          ]),
          const SizedBox(height: 2),

          Text(
            '${'fare_per'.tr} ${_unitWord(type.tripType!)}',
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
          ),
          const Spacer(),

          _priceRow(context, type),
        ]),
      ),
    );
  }

  // A discounted type carries what it was charged at before, struck through, so the saving shows.
  Widget _priceRow(BuildContext context, TripTypePrice type) {
    final double? price = type.price;
    final double? discounted = type.discountedPrice;
    final bool isDiscounted = price != null && discounted != null && discounted < price;

    // A price is never cut short: the two drop onto their own lines rather than ellipsing away.
    return Wrap(
      spacing: Dimensions.paddingSizeExtraSmall,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        Text(
          PriceConverter.convertPrice(discounted ?? price, forTaxi: true),
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
        ),

        if(isDiscounted)
          Text(
            PriceConverter.convertPrice(price, forTaxi: true),
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Theme.of(context).disabledColor,
              decoration: TextDecoration.lineThrough,
              decorationColor: Theme.of(context).disabledColor,
            ),
          ),
      ],
    );
  }

  // Only the types this vehicle is priced for in the chosen flow, as the API lists them.
  List<TripTypePrice> _offeredTypes(bool isSelfDrive) {
    return (widget.vehicle.pricing?.of(isSelfDrive)?.types ?? <TripTypePrice>[])
        .where((TripTypePrice type) => type.status == 1 && type.tripType != null).toList();
  }
}

// SUMMARY
// The trip type section on the vehicle details screen when no trip was set up beforehand: the driving
// option the vehicle offers and a card per trip type it is priced for, each showing the rate per unit
// with the original struck through when discounted. Marks itself required and pulses until one is picked.
