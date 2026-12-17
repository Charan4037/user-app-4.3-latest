import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class PermissionDialogWidget extends StatelessWidget {
  const PermissionDialogWidget({super.key, this.isLocationServiceOff = false});

  final bool isLocationServiceOff;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = ResponsiveHelper.isMobile(context);

    return DialogFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const DialogBadge(icon: Icons.location_off_outlined),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Text(
          isMobile
              ? isLocationServiceOff ? 'your_device_location_is_off_please_turn_it_on_to_use_your_current_location'.tr : 'you_denied_location_permission'.tr
              : 'please_enable_location_permission_from_browser_settings'.tr,
          textAlign: TextAlign.center,
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: ProfileTokens.of(context).text),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        isMobile ? DialogButtons(
          secondaryText: 'close'.tr,
          onSecondary: () => Navigator.pop(context),
          primaryText: 'settings'.tr,
          onPrimary: () async {
            await (isLocationServiceOff ? Geolocator.openLocationSettings() : Geolocator.openAppSettings());
            Get.back();
          },
        ) : DialogButtons(primaryText: 'close'.tr, onPrimary: () => Navigator.pop(context)),
      ]),
    );
  }
}

// SUMMARY
// Dialog shown when the app cannot read the device location. Explains either that location permission was denied
// or that the device location switch is off, and offers a Settings button that opens the matching system screen.
