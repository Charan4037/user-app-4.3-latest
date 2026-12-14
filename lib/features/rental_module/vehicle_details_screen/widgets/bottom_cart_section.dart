part of '../rental_vehicle_details_screen.dart';

class _BottomCartSection extends StatefulWidget {
  const _BottomCartSection({
    required this.vehicle, required this.totalVehicles, required this.tripSetUp,
    required this.tripTypeChosen, required this.onRequestTripType, this.openTripInfo = false, this.onTripInfoOpened, this.initialQuantity = 1,
  });
  final VehicleModel vehicle;
  final int totalVehicles;
  // Off a search the trip is already measured, so a total can be stated here. Reached any other
  // way the duration and destination are still missing, and the trip info sheet collects them.
  final bool tripSetUp;
  final bool tripTypeChosen;
  final VoidCallback onRequestTripType;
  // A rebooked trip arrives already set up, so its sheet opens on arrival with the booked quantity.
  final bool openTripInfo;
  final VoidCallback? onTripInfoOpened;
  final int initialQuantity;

  @override
  State<_BottomCartSection> createState() => _BottomCartSectionState();
}

class _BottomCartSectionState extends State<_BottomCartSection> {
  // Each visit starts a fresh booking, so a count left in the cart never carries into it.
  int _quantity = 1;

  // A vehicle with no units reported still rents as one; it is the ceiling that is missing, not the car.
  int get _maxQuantity => widget.totalVehicles > 0 ? widget.totalVehicles : 1;

  @override
  void initState() {
    super.initState();
    _quantity = widget.initialQuantity.clamp(1, _maxQuantity);
    if(widget.openTripInfo) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if(!mounted) {
          return;
        }
        widget.onTripInfoOpened?.call();
        _fitTripToVehicle(Get.find<TaxiLocationController>());
        _openTripInfo(Get.find<TaxiCartController>(), Get.find<TaxiLocationController>(), _quantity);
      });
    }
  }

  // The booked trip may ask for a driving option or type this vehicle no longer offers; it moves to one it does.
  void _fitTripToVehicle(TaxiLocationController locationController) {
    bool changed = false;
    final bool isSelfDrive = locationController.isSelfDrive;
    if(!_TripSetupSummary.offersFlow(widget.vehicle, isSelfDrive) && _TripSetupSummary.offersFlow(widget.vehicle, !isSelfDrive)
        && (isSelfDrive || TaxiLocationController.isSelfDriveBookable)) {
      locationController.setSelfDrive(!isSelfDrive);
      changed = true;
    }

    final List<String> offeredTypes = (widget.vehicle.pricing?.of(locationController.isSelfDrive)?.types ?? <TripTypePrice>[])
        .where((TripTypePrice type) => type.status == 1 && type.tripType != null)
        .map((TripTypePrice type) => type.tripType!).toList();
    if(offeredTypes.isNotEmpty && !offeredTypes.contains(locationController.tripType)) {
      locationController.selectTripType(offeredTypes.first);
      locationController.syncTripDurationFields();
      changed = true;
    }

    if(changed) {
      showCustomSnackBar('trip_adjusted_to_this_vehicle'.tr, isError: false);
    }
  }

  void _changeQuantity(int next) {
    if(next > _maxQuantity) {
      showCustomSnackBar('${'you_cant_add_more_than'.tr} $_maxQuantity ${'quantities_of_this_vehicle'.tr}');
      return;
    }
    if(next < 1) {
      return;
    }
    setState(() => _quantity = next);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxiCartController>(builder: (taxiCartController) {
      return GetBuilder<TaxiLocationController>(builder: (locationController) {
        final int quantity = _quantity;

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: [BoxShadow(color: Theme.of(context).disabledColor.withValues(alpha: 0.2), blurRadius: 10)],
          ),
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
          child: SafeArea(
            top: false,
            child: Column(children: [

              if(widget.tripSetUp) ...[
                _TripTotalView(vehicle: widget.vehicle, quantity: quantity, locationController: locationController),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],

              Row(children: [

                // The stepper keeps its own width, so the count is never squeezed between the buttons on a narrow phone.
                Row(mainAxisSize: MainAxisSize.min, children: [
                  QuantityButton(
                    onTap: taxiCartController.isLoading ? null : () => _changeQuantity(quantity - 1),
                    isIncrement: false,
                    color: taxiCartController.isLoading || quantity <= 1 ? Theme.of(context).disabledColor : null,
                  ),

                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 20),
                    child: Text(
                      quantity.toString(), textAlign: TextAlign.center,
                      style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
                    ),
                  ),

                  QuantityButton(
                    onTap: taxiCartController.isLoading ? null : () => _changeQuantity(quantity + 1),
                    isIncrement: true,
                    color: taxiCartController.isLoading || quantity >= _maxQuantity ? Theme.of(context).disabledColor : null,
                  ),
                ]),
                const SizedBox(width: Dimensions.paddingSizeSmall),

                Expanded(child: _buildActionButton(taxiCartController, locationController, quantity)),

              ]),

            ]),
          ),
        );
      });
    });
  }

  Widget _buildActionButton(TaxiCartController cartController, TaxiLocationController locationController, int quantity) {
    final String tripType = locationController.tripType;
    final TextEditingController? estimateCtrl = tripType == AppConstants.hourly
        ? locationController.estimateTimeController
        : tripType == AppConstants.dayWise
            ? locationController.estimateDayController
            : null;

    Widget render() {
      final bool needsTripType = !widget.tripTypeChosen;
      final bool estimateMissing = estimateCtrl != null && estimateCtrl.text.trim().isEmpty;
      return CustomButton(
        buttonText: needsTripType
            ? 'select_trip_type'.tr
            : estimateMissing ? 'choose_required_option'.tr : 'rent_this_car'.tr,
        isLoading: cartController.isLoading,
        color: needsTripType ? const Color(0xff93A2AE) : null,
        onPressed: estimateMissing && !needsTripType ? null : () {
          if(needsTripType) {
            widget.onRequestTripType();
            return;
          }
          _openTripInfo(cartController, locationController, quantity);
        },
      );
    }

    return estimateCtrl != null
        ? ValueListenableBuilder<TextEditingValue>(
            valueListenable: estimateCtrl,
            builder: (_, _, _) => render(),
          )
        : render();
  }

  void _openTripInfo(TaxiCartController cartController, TaxiLocationController locationController, int quantity) {
    // Self driven hangs a deposit and documents off an account, which a guest has not got.
    if(locationController.isSelfDrive && AuthHelper.isGuestLoggedIn()) {
      _askToLogIn();
      return;
    }
    // The trip starts from the address the account is set up with unless one was picked.
    locationController.setAccountPickupAddress();
    locationController.startRoundTripNowIfUnscheduled(
      Get.find<TaxiVendorController>().isScheduleAllowed(widget.vehicle.providerId),
    );

    Get.bottomSheet(
      _TripInfoSheet(
        vehicle: widget.vehicle,
        quantity: quantity,
        onContinue: () => _continueToCheckout(cartController, widget.vehicle, quantity),
      ),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }

  void _askToLogIn() {
    // Read before the sheet goes on top of it, so signing in returns to this vehicle.
    final String returnRoute = Get.currentRoute;

    ConfirmationBottomSheet.show(
      icon: Images.guestIcon,
      description: 'self_driven_trip_is_only_available_for_authenticated_user_do_you_want_to_login'.tr,
      noText: 'cancel'.tr,
      yesText: 'login'.tr,
      onYesPressed: () {
        Get.back();
        Get.toNamed(RouteHelper.getSignInRoute(returnRoute));
      },
    );
  }

  // The sheet has already checked the trip is complete, so the vehicle goes straight into the
  // cart and on to checkout. The cart screen is never shown.
  Future<void> _continueToCheckout(TaxiCartController cartController, VehicleModel vehicle, int quantity) async {
    final TaxiLocationController locationController = Get.find<TaxiLocationController>();

    if(!await locationController.ensureTripRouteMetrics()) {
      showCustomSnackBar('locations_can_not_be_same'.tr);
      return;
    }

    final bool added = await cartController.addToCart(RentalCartBuilder.buildFromTripSetup(
      vehicle: vehicle, quantity: quantity, locationController: locationController,
    ));
    // The api client has already shown whatever the server refused with.
    if(!added) {
      return;
    }

    await _dropOtherVehicles(cartController, vehicle);

    cartController.updateFirstTime();
    _closeSheet();
    Get.to(() => const RentalCheckoutScreen());
  }

  // Checkout carries one vehicle. A backend that does not read driven_by appends instead of
  // replacing, so anything the draft still holds besides this booking is dropped.
  Future<void> _dropOtherVehicles(TaxiCartController cartController, VehicleModel vehicle) async {
    if(cartController.cartList.length <= 1) {
      return;
    }
    // The line just added is the last one carrying this vehicle; every other line is left over.
    final Iterable<Carts> mine = cartController.cartList.where((Carts cart) => cart.vehicleId == vehicle.id);
    final Carts? booked = mine.isEmpty ? null : mine.last;
    final List<int> strays = cartController.cartList
        .where((Carts cart) => cart.id != null && cart.id != booked?.id)
        .map((Carts cart) => cart.id!).toList();

    if(strays.isNotEmpty) {
      await cartController.clearMultipleCart(strays);
    }
  }

  // Popped by identity: two awaited calls have passed, and the sheet may no longer be on top.
  void _closeSheet() {
    final BuildContext? sheetContext = Get.context;
    if(sheetContext == null) {
      return;
    }
    final ModalRoute<dynamic>? route = ModalRoute.of(sheetContext);
    if(route != null && route.isCurrent) {
      Navigator.of(sheetContext).pop();
    }
  }
}

// SUMMARY
// Bottom bar of the vehicle details page: quantity, the trip total once the trip is set up, and the button that
// opens the trip info sheet and takes the vehicle to checkout. A rebooked trip opens the sheet on arrival.
