import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ConfirmationDialog extends StatelessWidget {
  final String icon;
  final String? title;
  final String description;
  final Function onYesPressed;
  final bool isLogOut;
  final Function? onNoPressed;
  const ConfirmationDialog({super.key, required this.icon, this.title, required this.description, required this.onYesPressed,
    this.isLogOut = false, this.onNoPressed});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return DialogFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        DialogBadge(asset: icon),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        if(title != null) ...[
          Text(title!, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ],

        Text(description, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.textSecondary)),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        GetBuilder<OrderController>(builder: (orderController) {
          return !orderController.isLoading ? DialogButtons(
            secondaryText: isLogOut ? 'yes'.tr : 'no'.tr,
            onSecondary: () => isLogOut ? onYesPressed() : onNoPressed != null ? onNoPressed!() : Get.back(),
            primaryText: isLogOut ? 'no'.tr : 'yes'.tr,
            onPrimary: () => isLogOut ? Get.back() : onYesPressed(),
          ) : const Center(child: CircularProgressIndicator());
        }),
      ]),
    );
  }
}

// SUMMARY
// Yes or no confirmation dialog with an icon badge, optional title and a message. For log out the buttons swap so
// the safe choice stays the filled one.
