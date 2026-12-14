import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/rental_module/select_vehicle_screen/screens/vehicle_search_result_screen.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/rental_set_location_screen.dart';
import 'package:sixam_mart/features/rental_module/widgets/rental_date_time_picker_sheet.dart';
import 'package:sixam_mart/features/rental_module/widgets/trip_duration_sheet.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class RentalSearchVehicleCard extends StatelessWidget {
  const RentalSearchVehicleCard({super.key});

  // The types that are paid by duration, and so ask for a count.
  static const List<String> _durationTypes = ['hourly', 'day_wise', 'monthly'];

  // The wording each type the API names is offered under.
  static const Map<String, String> _tripTypeLabels = {
    'hourly': 'hour_wise', 'day_wise': 'day_wise', 'monthly': 'monthly',
    'one_way': 'one_way_trip', 'round_way': 'round_trip',
  };

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxiLocationController>(builder: (locationController) {
      final ({String? value, String? hint}) schedule = _schedule(locationController);
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
          border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
        ),
        child: Column(children: [

          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            // The dropdown stretches to the toggle's height so the two boxes line up.
            child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: _DriveModeToggle(locationController: locationController)),
              const SizedBox(width: Dimensions.paddingSizeLarge),
              Expanded(child: _TripTypeDropdown(locationController: locationController)),
            ])),
          ),
          _divider(context, inset: false),

          _CardRow(
            iconImage: Images.taxiMapPinIcon,
            value: _pickupLabel(locationController),
            onTap: () => Get.to(() => RentalSetLocationScreen(
              showDestination: TaxiLocationController.destinationTripTypes.contains(locationController.tripType),
            )),
            connectToNext: TaxiLocationController.destinationTripTypes.contains(locationController.tripType),
          ),

          if(TaxiLocationController.destinationTripTypes.contains(locationController.tripType))
            _CardRow(
              iconImage: Images.taxiNavigationIcon,
              value: locationController.toAddress?.address,
              placeholder: 'add_destination'.tr,
              isDestination: true,
              onTap: () => Get.to(() => const RentalSetLocationScreen(
                showDestination: true, editDestination: true,
              )),
            ),
          _divider(context),

          if(_durationTypes.contains(locationController.tripType)) ...[
            _CardRow(
              iconImage: Images.taxiCarSideOutlineIcon,
              value: '${locationController.tripDuration} ${TaxiLocationController.durationUnitOf(locationController.tripType).tr}',
              onTap: () => Get.bottomSheet(
                const TripDurationSheet(),
                backgroundColor: Colors.transparent, isScrollControlled: true,
              ),
            ),
            _divider(context),
          ],

          _CardRow(
            iconImage: Images.taxiCalendarClockIcon,
            value: schedule.value,
            hintSuffix: schedule.hint,
            placeholder: 'select_date_and_time'.tr,
            onTap: () => Get.bottomSheet(
              RentalDateTimePickerSheet(fromCart: false, isRoundTrip: locationController.tripType == 'round_way'),
              backgroundColor: Colors.transparent, isScrollControlled: true,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: CustomButton(
              buttonText: 'search_vehicle'.tr,
              radius: Dimensions.radiusDefault,
              height: 45,
              onPressed: () {
                // The pickup may have been cleared on the location screen; the card already shows the account address.
                locationController.setAccountPickupAddress();
                final String? error = locationController.tripSetupError;
                if(error != null) {
                  showCustomSnackBar(error.tr);
                  return;
                }
                Get.to(() => const VehicleSearchResultScreen());
              },
            ),
          ),
        ]),
      );
    });
  }

  Widget _divider(BuildContext context, {bool inset = true}) {
    return Divider(
      height: 1, thickness: 1,
      // Stops and starts on the same rail as the row icons and the search button.
      indent: inset ? Dimensions.paddingSizeDefault : 0,
      endIndent: inset ? Dimensions.paddingSizeDefault : 0,
      color: Theme.of(context).disabledColor.withValues(alpha: 0.15),
    );
  }

  // A round trip is only fully scheduled once it returns, but the start it already has stays on
  // show rather than collapsing back to the placeholder while the return is still missing.
  ({String? value, String? hint}) _schedule(TaxiLocationController locationController) {
    final String? scheduled = locationController.tripScheduleLabel;
    if(scheduled != null) {
      return (value: scheduled, hint: null);
    }
    final DateTime? start = locationController.finalTripDateTime;
    if(start == null) {
      return (value: null, hint: null);
    }
    return (value: DateConverter.tripDateTimeLabel(start), hint: 'return_date_and_time'.tr);
  }

  String? _pickupLabel(TaxiLocationController locationController) {
    final AddressModel? pickup = locationController.pickupOrAccountAddress;
    if(pickup?.address == null || pickup!.address!.isEmpty) {
      return null;
    }
    final String? type = pickup.addressType;
    // Everything picked on the map is typed 'other', which is not worth a label of its own.
    if(type == null || type.isEmpty || type.startsWith('other')) {
      return pickup.address;
    }
    return '${type.tr} : ${pickup.address}';
  }

}

class _DriveModeToggle extends StatelessWidget {
  final TaxiLocationController locationController;
  const _DriveModeToggle({required this.locationController});

  @override
  Widget build(BuildContext context) {
    // Self-driven opens only when the platform says so; until then the trip is driver-driven and
    // the toggle says which rather than leaving a gap where it was.
    final bool canSelfDrive = TaxiLocationController.isSelfDriveBookable;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
      child: Container(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
        // The selected chip runs corner to corner and takes its rounding from the track it sits in.
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _modeChip(context, 'driver'.tr, Images.taxiDriverModeIcon,
              !locationController.isSelfDrive || !canSelfDrive, false),

          if(canSelfDrive)
            _modeChip(context, 'self'.tr, Images.taxiSelfDriveModeIcon, locationController.isSelfDrive, true),
        ]),
      ),
    );
  }

  Widget _modeChip(BuildContext context, String label, String iconImage, bool isSelected, bool selfDrive) {
    // Inverted against the card rather than painted black, so the chip reads in either theme.
    final Color foreground = isSelected ? Theme.of(context).cardColor : Theme.of(context).disabledColor;
    return Expanded(child: InkWell(
      onTap: isSelected ? null : () {
        locationController.resetTripSetup();
        locationController.setSelfDrive(selfDrive);
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        color: isSelected ? Theme.of(context).textTheme.bodyLarge?.color : Colors.transparent,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          CustomAssetImageWidget(iconImage, height: 14, width: 14, color: foreground),
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
          Text(label, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: foreground)),
        ]),
      ),
    ));
  }
}

class _TripTypeDropdown extends StatelessWidget {
  final TaxiLocationController locationController;
  const _TripTypeDropdown({required this.locationController});

  @override
  Widget build(BuildContext context) {
    // The platform decides which types each flow offers; the card only words them.
    final Map<String, String> tripTypes = Map<String, String>.fromEntries(
      RentalSearchVehicleCard._tripTypeLabels.entries.where((MapEntry<String, String> type) =>
          TaxiLocationController.bookableTripTypes(locationController.isSelfDrive).contains(type.key)),
    );
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall, right: Dimensions.paddingSizeExtraSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
      ),
      child: DropdownButton<String>(
        // Another screen can still hold a type this card no longer offers, which a value would assert on.
        value: tripTypes.containsKey(locationController.tripType) ? locationController.tripType : null,
        isExpanded: true,
        hint: Text('trip_type'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
        items: tripTypes.entries.map((MapEntry<String, String> type) => DropdownMenuItem<String>(
          value: type.key,
          child: Text(type.value.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
        )).toList(),
        onChanged: (String? type) {
          if(type == null || type == locationController.tripType) {
            return;
          }
          locationController.resetTripSetup();
          locationController.selectTripType(type);
        },
        underline: const SizedBox(),
        isDense: true,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        icon: Icon(Icons.keyboard_arrow_down_rounded, color: Theme.of(context).textTheme.bodyLarge?.color),
      ),
    );
  }
}

class _CardRow extends StatelessWidget {
  final String iconImage;
  final String? value;
  final String? placeholder;
  // The destination sits right under the pickup it belongs to, and is edited from that row's pencil.
  final bool isDestination;
  final bool connectToNext;
  // Trails the value in muted text, for the half of a round trip that is still missing.
  final String? hintSuffix;
  final VoidCallback onTap;
  const _CardRow({
    required this.iconImage, required this.value, this.placeholder,
    this.isDestination = false, this.connectToNext = false, this.hintSuffix, required this.onTap,
  });

  static const Color _actionBlue = Color(0xFF3979E0);
  static const double _iconSize = 16;

  @override
  Widget build(BuildContext context) {
    final bool hasValue = value != null && value!.isNotEmpty;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Dimensions.paddingSizeDefault, isDestination ? 0 : Dimensions.paddingSizeDefault,
          Dimensions.paddingSizeDefault, connectToNext ? 0 : Dimensions.paddingSizeDefault,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            CustomAssetImageWidget(iconImage, height: _iconSize, width: _iconSize, color: Theme.of(context).disabledColor),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Expanded(child: Text.rich(
              TextSpan(
                text: hasValue ? value! : placeholder ?? '',
                children: hasValue && hintSuffix != null ? [TextSpan(
                  text: '  -  $hintSuffix',
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor,
                  ),
                )] : null,
              ),
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: hasValue ? Theme.of(context).textTheme.bodyLarge?.color
                    : isDestination ? _actionBlue : Theme.of(context).disabledColor,
              ),
            )),

            if(!isDestination) ...[
              const SizedBox(width: Dimensions.paddingSizeSmall),
              const Icon(Icons.edit_outlined, size: 18, color: _actionBlue),
            ],
          ]),

          // Ties the pickup to the destination under it, centred beneath the icon the way the two halves of a trip read.
          if(connectToNext) Padding(
            padding: const EdgeInsetsDirectional.only(start: (_iconSize - _Connector.width) / 2),
            child: _Connector(color: Theme.of(context).disabledColor.withValues(alpha: 0.5)),
          ),
        ]),
      ),
    );
  }
}

class _Connector extends StatelessWidget {
  final Color color;
  const _Connector({required this.color});

  static const double width = 2;

  // Short at both ends and long in the middle, so the line reads as running between the two points.
  static const List<double> _dashes = [2, 4, 2];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 1),
      child: Column(children: List<Widget>.generate(_dashes.length, (int index) => Container(
        width: width, height: _dashes[index],
        margin: EdgeInsets.only(top: index == 0 ? 0 : 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(1)),
      ))),
    );
  }
}

// SUMMARY
// The search card at the top of the rental home. Holds the drive mode, the rent type, the pickup
// address, whether the trip returns, and when it starts, and opens the vehicle list with them.
