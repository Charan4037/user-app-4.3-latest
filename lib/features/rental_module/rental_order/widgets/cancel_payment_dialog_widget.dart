import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class CancelPaymentDialogWidget extends StatelessWidget {
  const CancelPaymentDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final Color danger = Theme.of(context).colorScheme.error;

    return DialogFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        DialogBadge(icon: Icons.error_outline_rounded, color: danger),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Text(
          'do_you_want_to_cancel_this_payment'.tr, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: ProfileTokens.of(context).text),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        DialogButtons(
          primaryText: 'cancel_payment'.tr,
          primaryColor: danger,
          onPrimary: () {
            if(Get.isDialogOpen!){
              Get.back();
            }
            Get.back();
          },
        ),
      ]),
    );
  }
}

// SUMMARY
// Dialog asking whether to cancel a rental payment, with a single cancel-payment button that closes the dialog and
// the payment page.
