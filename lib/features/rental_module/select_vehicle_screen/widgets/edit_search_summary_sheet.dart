
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/widgets/rental_date_time_picker_sheet.dart';
import 'package:sixam_mart/features/rental_module/widgets/rental_drive_mode_toggle.dart';
import 'package:sixam_mart/features/rental_module/widgets/trip_duration_stepper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class EditSearchSummarySheet extends StatelessWidget {
  const EditSearchSummarySheet({super.key});

  // An address is set on a full screen, and a screen opened over a sheet leaves the address flow
  // closing routes it never opened. The sheet asks for the edit and steps aside instead.
  static const String updateSearch = 'update_search';
  static const String editPickup = 'edit_pickup';
  static const String editDestination = 'edit_destination';

  static const List<String> _durationTypes = ['hourly', 'day_wise', 'monthly'];

  // What each type the API names is called here, and what it is charged by.
  static const Map<String, List<String>> _tripTypeLabels = {
    'hourly': ['hour_wise', 'fair_per_hour'],
    'day_wise': ['day_wise', 'fair_per_day'],
    'monthly': ['month_wise', 'fair_per_month'],
    'one_way': ['one_way', 'fair_per_kilometer'],
    'round_way': ['round_way', 'fair_per_kilometer'],
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).top,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: GetBuilder<TaxiLocationController>(builder: (locationController) {
        return Column(children: [
          // The sheet route strips the top inset, so the status bar height is read from the view.
          SizedBox(height: MediaQueryData.fromView(View.of(context)).padding.top),

          _header(context),
          Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),

          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              RentalDriveModeToggle(locationController: locationController),
              const SizedBox(height: Dimensions.paddingSizeLarge),

              _EditableRow(
                title: 'pickup_location'.tr,
                value: locationController.fromAddress?.address,
                placeholder: 'set_pickup_location'.tr,
                addressType: locationController.fromAddress?.addressType,
                onEdit: () => Get.back(result: editPickup),
              ),
              _divider(context),

              Text('select_trip_type'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
              const SizedBox(height: 2),
              Text(
                'choose_your_preferable_trip_type_at_best_price'.tr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),

              ..._tripTypeTiles(context, locationController),
              _divider(context),

              _EditableRow(
                title: 'start_date_and_time'.tr,
                value: locationController.tripScheduleLabel,
                placeholder: 'select_date_and_time'.tr,
                onEdit: () => _openSchedule(locationController),
              ),
            ]),
          )),

          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: SafeArea(top: false, child: CustomButton(
              buttonText: 'update_search'.tr,
              radius: Dimensions.radiusDefault,
              onPressed: () {
                final String? error = locationController.tripSetupError;
                if(error != null) {
                  showCustomSnackBar(error.tr);
                  return;
                }
                Get.back(result: updateSearch);
              },
            )),
          ),
        ]);
      }),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      child: Row(children: [
        Expanded(child: Text('edit_search_summary'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge))),

        InkWell(
          onTap: () => Get.back(),
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.12), shape: BoxShape.circle,
            ),
            child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
        ),
      ]),
    );
  }

  Widget _divider(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
      child: Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
    );
  }

  List<Widget> _tripTypeTiles(BuildContext context, TaxiLocationController locationController) {
    final List<String> types = TaxiLocationController.bookableTripTypes(locationController.isSelfDrive)
        .where((String type) => _tripTypeLabels.containsKey(type)).toList();

    return types.map((String type) {
      final bool isSelected = type == locationController.tripType;

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _TripTypeTile(
          title: _tripTypeLabels[type]![0].tr,
          subtitle: _tripTypeLabels[type]![1].tr,
          isSelected: isSelected,
          onTap: isSelected ? null : () {
            locationController.resetTripSetup();
            locationController.selectTripType(type);
          },
        ),

        // The length and the destination only belong under the type that asks for them.
        if(isSelected && _durationTypes.contains(type)) ...[
          _fieldLabel(context, 'trip_time'.tr),

          TripDurationStepper(
            duration: locationController.tripDuration,
            unitLabel: TaxiLocationController.durationUnitOf(type),
            onChanged: locationController.setTripDuration,
          ),
        ],

        if(isSelected && TaxiLocationController.destinationTripTypes.contains(type)) ...[
          _fieldLabel(context, 'destination'.tr),

          _DestinationField(address: locationController.toAddress?.address),
        ],
        const SizedBox(height: Dimensions.paddingSizeDefault),
      ]);
    }).toList();
  }

  Widget _fieldLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      child: Row(children: [
        Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
        Text(' *', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).colorScheme.error)),
      ]),
    );
  }

  void _openSchedule(TaxiLocationController locationController) {
    Get.bottomSheet(
      RentalDateTimePickerSheet(fromCart: false, isRoundTrip: locationController.tripType == 'round_way'),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }
}

class _DestinationField extends StatelessWidget {
  final String? address;
  const _DestinationField({required this.address});

  @override
  Widget build(BuildContext context) {
    final bool hasAddress = address != null && address!.isNotEmpty;

    // Boxed the same way as the trip time above it, since both answer the type they sit under.
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
      ),
      child: CustomInkWell(
        onTap: () => Get.back(result: EditSearchSummarySheet.editDestination),
        radius: Dimensions.radiusDefault,
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
        child: Row(children: [
          Icon(Icons.near_me_outlined, size: 20, color: Theme.of(context).disabledColor),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Expanded(child: Text(
            hasAddress ? address! : 'add_destination'.tr,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: hasAddress ? Theme.of(context).textTheme.bodyLarge?.color : Theme.of(context).primaryColor,
            ),
          )),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Icon(Icons.edit_outlined, size: 18, color: Theme.of(context).primaryColor),
        ]),
      ),
    );
  }
}

class _TripTypeTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback? onTap;
  const _TripTypeTile({required this.title, required this.subtitle, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return CustomInkWell(
      onTap: onTap,
      radius: Dimensions.radiusSmall,
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
          const SizedBox(height: 2),
          Text(subtitle, style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
          )),
        ])),

        Container(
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
        ),
      ]),
    );
  }
}

class _EditableRow extends StatelessWidget {
  final String title;
  final String? value;
  final String placeholder;
  final String? addressType;
  final VoidCallback onEdit;
  const _EditableRow({
    required this.title, required this.value, required this.placeholder, this.addressType, required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasValue = value != null && value!.isNotEmpty;
    // Everything picked on the map is typed 'other', which is not worth a label of its own.
    final bool showType = addressType != null && addressType!.isNotEmpty && !addressType!.startsWith('other');

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
        const SizedBox(height: 2),

        RichText(text: TextSpan(children: [
          if(hasValue && showType)
            TextSpan(
              text: '${addressType!.tr} : ',
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
          TextSpan(
            text: hasValue ? value : placeholder,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: hasValue ? Theme.of(context).disabledColor : Theme.of(context).primaryColor,
            ),
          ),
        ])),
      ])),
      const SizedBox(width: Dimensions.paddingSizeSmall),

      InkWell(
        onTap: onEdit,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
          child: Icon(Icons.edit_outlined, size: 20, color: Theme.of(context).primaryColor),
        ),
      ),
    ]);
  }
}

// SUMMARY
// Full-height sheet for changing a search that has already run: the drive mode, the pickup and
// destination, the trip type with the length it is charged by, and when the trip starts and returns.
// Closes with a true result once the trip is complete, so the results can be fetched again.
