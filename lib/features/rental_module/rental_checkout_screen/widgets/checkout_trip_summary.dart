part of '../rental_checkout_screen.dart';

class _CheckoutTripSummary extends StatelessWidget {
  const _CheckoutTripSummary({required this.userData, required this.cart, required this.charges, required this.startPassed, required this.startPassedKey, required this.onEditTime});

  final UserData userData;
  final Carts cart;
  final CartCharges? charges;
  final bool startPassed;
  final GlobalKey startPassedKey;
  final VoidCallback onEditTime;

  // The arrow sits in a column as wide as the icon badges, so the three line up down the card.
  static const double _iconColumnWidth = 32;

  @override
  Widget build(BuildContext context) {
    return _CheckoutCard(
      title: 'trip_summary'.tr,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Container(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
          ),
          child: IntrinsicHeight(child: Row(children: [
            Expanded(child: _fact(context, 'drive_by'.tr, _driveModeLabel())),
            _divider(context),
            Expanded(child: _fact(context, 'trip_type'.tr, _tripTypeLabel())),
            _divider(context),
            Expanded(child: _fact(context, _durationHeading, _durationLabel(context))),
          ])),
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        _row(context, Icons.calendar_today_outlined, 'time_and_date'.tr, _scheduleLabel(), null),
        if(startPassed) _startPassedNotice(context),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
          child: Divider(height: 1, thickness: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.25)),
        ),

        // A self driven car is collected at the provider, so where the customer searched from is
        // not where the trip begins — the provider is.
        if(_isSelfDrive)
          _providerRow(context)
        else ...[
          _row(context, Icons.location_on_outlined, 'start_from'.tr, userData.pickupLocation?.locationName ?? '',
              userData.pickupLocation?.locationType, singleLine: true),

          if(TaxiLocationController.destinationTripTypes.contains(userData.rentalType)
              && (userData.destinationLocation?.locationName ?? '').isNotEmpty) ...[
            Container(
              width: _iconColumnWidth,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
              child: Icon(
                userData.rentalType == 'round_way' ? Icons.swap_vert : Icons.arrow_downward,
                size: 18, color: Theme.of(context).disabledColor,
              ),
            ),

            _row(context, Icons.near_me_outlined, 'trip_to'.tr, userData.destinationLocation!.locationName!,
                userData.destinationLocation?.locationType, singleLine: true),
          ],
        ],
      ]),
    );
  }

  bool get _isSelfDrive => userData.drivenBy == null
      ? Get.find<TaxiLocationController>().isSelfDrive : userData.drivenBy == 'self';

  // The cart's own provider carries no logo, and the vehicle's can come empty, so the provider the customer
  // came through is the next best place, matched by id so another provider's logo is never borrowed.
  String _providerLogo(int? providerId) {
    final vehicleDetails = Get.find<TaxiHomeController>().vehicleDetailsModel;
    final vendor = Get.find<TaxiVendorController>().taxiVendor;
    final List<String?> candidates = [
      cart.provider?.logoFullUrl,
      cart.vehicle?.provider?.logoFullUrl,
      vehicleDetails?.providerId == providerId ? vehicleDetails?.provider?.logoFullUrl : null,
      vendor?.id == providerId ? vendor?.logoFullUrl : null,
    ];
    return candidates.firstWhere((String? url) => (url ?? '').isNotEmpty, orElse: () => '') ?? '';
  }

  Widget _providerRow(BuildContext context) {
    final int? providerId = cart.provider?.id ?? cart.vehicle?.providerId;
    final String name = cart.provider?.name ?? cart.vehicle?.provider?.name ?? '';
    // Where a self driven car is collected is the provider's own address, which the cart names in
    // its charges; the provider records are only read when the backend sent no charges block.
    final String address = charges?.pickupLocation?.locationName
        ?? cart.provider?.address
        ?? cart.vehicle?.provider?.address
        ?? Get.find<TaxiVendorController>().taxiVendor?.address ?? '';

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipOval(child: CustomImage(image: _providerLogo(providerId), height: 44, width: 44, fit: BoxFit.cover)),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          RichText(
            maxLines: 1, overflow: TextOverflow.ellipsis,
            text: TextSpan(children: [
              TextSpan(text: name, style: robotoBold.copyWith(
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

        if(providerId != null)
          CustomInkWell(
            onTap: () => Get.to(() => ProviderDetailScreen(vendorId: providerId)),
            radius: Dimensions.radiusSmall,
            padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
            child: const Icon(Icons.open_in_new, size: 18, color: Colors.blue),
          ),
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
          TextSpan(text: 'pick_up_and_return_at_the_providers_location'.tr, style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
          )),
        ])),
      ),
    ]);
  }

  Widget _startPassedNotice(BuildContext context) {
    final Color error = Theme.of(context).colorScheme.error;

    return Container(
      key: startPassedKey,
      margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(color: error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
      child: Row(children: [
        Icon(Icons.error_outline, size: 18, color: error),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),

        Expanded(child: Text(
          'trip_start_time_has_passed_please_choose_new_time'.tr,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: error),
        )),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        CustomInkWell(
          onTap: onEditTime,
          radius: Dimensions.radiusSmall,
          padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.mode_edit_outline_outlined, size: 16, color: Colors.blue),
            const SizedBox(width: 2),
            Text('edit'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.blue)),
          ]),
        ),
      ]),
    );
  }

  Widget _divider(BuildContext context) {
    return VerticalDivider(
      width: 1, thickness: 1, indent: 2, endIndent: 2,
      color: Theme.of(context).disabledColor.withValues(alpha: 0.25),
    );
  }

  Widget _fact(BuildContext context, String label, String value) {
    return Column(children: [
      Text(label, textAlign: TextAlign.center, style: robotoRegular.copyWith(
        fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
      )),
      const SizedBox(height: 2),
      Text(
        value, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
      ),
    ]);
  }

  Widget _row(BuildContext context, IconData icon, String label, String value, String? addressType, {bool singleLine = false}) {
    // Everything picked on the map is typed 'other', which is not worth a label of its own.
    final bool showType = addressType != null && addressType.isNotEmpty && !addressType.startsWith('other');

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

        RichText(
          maxLines: singleLine ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(children: [
          if(showType)
            TextSpan(text: '${addressType.tr} : ', style: robotoBold.copyWith(
              fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
            )),
          TextSpan(text: value, style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
          )),
        ])),
      ])),
    ]);
  }

  String _driveModeLabel() {
    final bool isSelfDrive = userData.drivenBy == null
        ? Get.find<TaxiLocationController>().isSelfDrive : userData.drivenBy == 'self';
    return (isSelfDrive ? 'self_driven' : 'driver_driven').tr;
  }

  String _tripTypeLabel() => TaxiLocationController.tripTypeLabelOf(userData.rentalType ?? '');

  // A trip driven to a place is measured by its route, not by a length the customer picked.
  String get _durationHeading {
    final String type = userData.rentalType ?? '';
    return (TaxiLocationController.destinationTripTypes.contains(type) || type == AppConstants.distanceWise)
        ? 'distance'.tr : 'duration'.tr;
  }

  String _durationLabel(BuildContext context) {
    final String type = userData.rentalType ?? '';
    if(TaxiLocationController.destinationTripTypes.contains(type) || type == AppConstants.distanceWise) {
      // The route is measured and stored in km; a mile business sees it converted.
      final String unit = DistanceConverter.unitSuffix;
      final double distance = DistanceConverter.fromKilometres(userData.distance ?? 0);
      return '${DistanceConverter.number(distance)}$unit';
    }

    final double hours = userData.estimatedHours ?? 0;
    final int length = userData.duration ?? (type == 'day_wise' ? (hours / 24).round() : hours.round());
    return '$length ${TaxiLocationController.durationUnitOf(type).tr}';
  }

  String _scheduleLabel() => DateConverter.tripScheduleLabel(userData.pickupTime, userData.returnAt);
}

// SUMMARY
// The trip summary card on the rental checkout: the driving option, trip type and length the
// booking was built with, when it starts and where it is collected.
