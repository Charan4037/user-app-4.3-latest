import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/features/order/domain/models/order_model.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class OfflineSuccessDialog extends StatelessWidget {
  final int? orderId;
  const OfflineSuccessDialog({super.key, required this.orderId, });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return DialogFrame(
      maxWidth: 500,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        DialogBadge(icon: Icons.check_circle_outline, color: t.brand),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Text(
          'order_payment_details_submitted_successfully'.tr,
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        RichText(textAlign: TextAlign.center, text: TextSpan(children: [
          TextSpan(text: 'after_verify_payment_details_your_order'.tr, style: robotoRegular.copyWith(color: t.textSecondary)),
          TextSpan(text: ' #$orderId ', style: robotoBold.copyWith(color: t.brand)),
          TextSpan(text: 'will_be_confirmed'.tr, style: robotoRegular.copyWith(color: t.textSecondary)),
        ])),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        GetBuilder<OrderController>(builder: (orderController) {
          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: t.fieldFill,
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
              border: Border.all(color: t.cardBorder),
            ),
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('payment_info'.tr, style: robotoBold.copyWith(color: t.text)),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              orderController.trackModel != null ? ListView.builder(
                itemCount: orderController.trackModel!.offlinePayment!.input!.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  Input data = orderController.trackModel!.offlinePayment!.input![index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(flex: 4, child: Text(data.userInput.toString().replaceAll('_', ' '), maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(color: t.textSecondary))),
                      Text(': ', style: robotoMedium.copyWith(color: t.textSecondary)),
                      Expanded(flex: 8, child: Text(data.userData.toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(color: t.text))),
                    ]),
                  );
                },
              ) : const SizedBox(),
            ]),
          );
        }),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        RichText(textAlign: TextAlign.center, text: TextSpan(children: [
          TextSpan(text: '*', style: robotoMedium.copyWith(color: Colors.red)),
          TextSpan(text: 'offline_order_note'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textSecondary)),
        ])),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        DialogButtons(primaryText: 'ok'.tr, onPrimary: () => Get.back()),
      ]),
    );
  }
}

// SUMMARY
// Dialog shown after an offline payment is submitted. Confirms the order number, lists the payment details the customer entered and tells them the order will be confirmed after verification.
