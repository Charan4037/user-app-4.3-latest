import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class RentalDriveModeToggle extends StatelessWidget {
  final TaxiLocationController locationController;
  final VoidCallback? onChanged;
  const RentalDriveModeToggle({super.key, required this.locationController, this.onChanged});

  @override
  Widget build(BuildContext context) {
    // Self driven opens only when the platform says so; until then the trip is driver driven and
    // the toggle says which rather than leaving a gap where it was.
    final bool canSelfDrive = TaxiLocationController.isSelfDriveBookable;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Row(children: [
        Expanded(child: _modeChip(context, 'driver'.tr, Images.taxiDriverModeIcon,
            !locationController.isSelfDrive || !canSelfDrive, false)),

        if(canSelfDrive)
          Expanded(child: _modeChip(context, 'self'.tr, Images.taxiSelfDriveModeIcon, locationController.isSelfDrive, true)),
      ]),
    );
  }

  Widget _modeChip(BuildContext context, String label, String iconImage, bool isSelected, bool selfDrive) {
    // Inverted against the card rather than painted black, so the chip reads in either theme.
    final Color foreground = isSelected ? Theme.of(context).cardColor : Theme.of(context).disabledColor;

    return InkWell(
      onTap: isSelected ? null : () {
        locationController.switchDriveMode(selfDrive);
        onChanged?.call();
      },
      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).textTheme.bodyLarge?.color : Colors.transparent,
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          CustomAssetImageWidget(iconImage, height: 14, width: 14, color: foreground),
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
          Text(label, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: foreground)),
        ]),
      ),
    );
  }
}

// SUMMARY
// The Driver / Self switch the rental screens share. Shows which flow the trip is on, offers the
// other only where the platform opens self driven, and brings back the setup a flow had when it is
// switched back to, or a fresh one the first time.
