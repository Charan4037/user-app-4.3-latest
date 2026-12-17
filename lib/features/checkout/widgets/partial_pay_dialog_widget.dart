import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/checkout/controllers/checkout_controller.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';

class PartialPayDialogWidget extends StatelessWidget {
  final bool isPartialPay;
  final double totalPrice;
  const PartialPayDialogWidget({super.key, required this.isPartialPay, required this.totalPrice});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double walletBalance = Get.find<ProfileController>().userInfoModel!.walletBalance!;

    return DialogFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: InkWell(
            onTap: Get.back,
            customBorder: const CircleBorder(),
            child: Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall), child: Icon(Icons.close, color: t.textMuted)),
          ),
        ),

        const DialogBadge(asset: Images.note),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Text('note'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text)),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Text(
          isPartialPay ? 'you_do_not_have_sufficient_balance_to_pay_full_amount_via_wallet'.tr : 'you_can_pay_the_full_amount_with_your_wallet'.tr,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.textSecondary), textAlign: TextAlign.center,
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Text(
          isPartialPay ? 'want_to_pay_partially_with_wallet'.tr : 'want_to_pay_via_wallet'.tr,
          style: robotoSemiBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.brand), textAlign: TextAlign.center,
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            color: t.brand.withValues(alpha: t.dark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
          ),
          child: Column(children: [
            Image.asset(Images.partialWallet, height: 32, width: 32),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            FittedBox(fit: BoxFit.scaleDown, child: Text(PriceConverter.convertPrice(walletBalance), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeOverLarge, color: t.brand))),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            Text(
              isPartialPay ? 'can_be_paid_via_wallet'.tr : '${'remaining_wallet_balance'.tr}: ${PriceConverter.convertPrice(walletBalance - totalPrice)}',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.textMuted), textAlign: TextAlign.center,
            ),
          ]),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        DialogButtons(
          secondaryText: 'no'.tr,
          onSecondary: () {
            Get.find<CheckoutController>().setPaymentMethod(-1);
            if(Get.find<CheckoutController>().isPartialPay){
              Get.find<CheckoutController>().changePartialPayment();
            }
            Get.back();
          },
          primaryText: 'yes_pay'.tr,
          onPrimary: () {
            if(isPartialPay){
              if(!Get.find<CheckoutController>().isPartialPay){
                Get.find<CheckoutController>().changePartialPayment();
              }
            }else{
              Get.find<CheckoutController>().setPaymentMethod(1);
            }
            Get.back();
          },
        ),
      ]),
    );
  }
}

// SUMMARY
// Dialog offered at checkout when the wallet can pay all or part of the order. Shows the wallet balance and asks the
// customer to pay with the wallet or not.
