import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/address/controllers/address_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class AddressConfirmDialogue extends StatelessWidget {
  final String icon;
  final String? title;
  final String description;
  final Function onYesPressed;
  const AddressConfirmDialogue({super.key, required this.icon, this.title, required this.description, required this.onYesPressed});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color danger = Theme.of(context).colorScheme.error;

    return DialogFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        DialogBadge(asset: icon, color: danger),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        if(title != null) ...[
          Text(title!, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ],

        Text(description, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.textSecondary)),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        GetBuilder<AddressController>(builder: (addressController) {
          return !addressController.isLoading ? DialogButtons(
            secondaryText: 'cancel'.tr,
            onSecondary: Get.back,
            primaryText: 'delete'.tr,
            onPrimary: () => onYesPressed(),
            primaryColor: danger,
          ) : const Center(child: CircularProgressIndicator());
        }),
      ]),
    );
  }
}

// SUMMARY
// Delete-address confirmation dialog with a red icon badge, a message, and cancel and delete buttons.
