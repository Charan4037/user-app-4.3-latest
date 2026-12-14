import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/radio_dot.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class DepositClaimSheet extends StatefulWidget {
  final TripDeposit deposit;
  final ValueChanged<String> onConfirmed;
  const DepositClaimSheet({super.key, required this.deposit, required this.onConfirmed});

  @override
  State<DepositClaimSheet> createState() => _DepositClaimSheetState();
}

class _DepositClaimSheetState extends State<DepositClaimSheet> {
  static const Color _accent = Colors.green;

  late String _method = (widget.deposit.walletClaimOption ?? false) ? 'wallet' : 'offline';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      // Top padding is the sheet's own 16, so the close button sits in the corner.

      child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

        Align(alignment: AlignmentDirectional.topEnd, child: InkWell(
          onTap: () => Get.back(),
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            margin: const EdgeInsets.only(right: Dimensions.paddingSizeExtraSmall, left: Dimensions.paddingSizeExtraSmall),
            decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(Icons.close, size: 16, color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
        )),

        Padding(
          padding: const EdgeInsets.fromLTRB(
            Dimensions.paddingSizeLarge, 0, Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('request_security_deposit'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),

              RichText(text: TextSpan(children: [
                TextSpan(text: '${'choose_how_you_would_like_to_receive_your'.tr} ', style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor,
                )),
                TextSpan(text: PriceConverter.convertPrice(widget.deposit.amount ?? 0, forTaxi: true), style: robotoBold.copyWith(
                  fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color,
                )),
                TextSpan(text: ' ${'security_deposit_in_sentence'.tr}', style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor,
                )),
              ])),
              const SizedBox(height: Dimensions.paddingSizeLarge),

              // Only the ways the platform actually offers this customer are listed.
              if(widget.deposit.walletClaimOption ?? false)
                _option(context, 'wallet', Images.claimWalletIcon, 'wallet'.tr, 'receive_the_money_directly_in_your_wallet'.tr),

              if(widget.deposit.offlineClaimOption ?? false)
                _option(context, 'offline', Images.claimOfflineIcon, 'offline'.tr, 'receive_the_money_through_your_preferred_payment_method'.tr),

              const SizedBox(height: Dimensions.paddingSizeExtraLarge),

              CustomButton(
                buttonText: 'confirm_and_continue'.tr,
                color: _accent,
                radius: Dimensions.radiusDefault,
                onPressed: () {
                  Get.back();
                  widget.onConfirmed(_method);
                },
              ),
            ],
          ),
        ),

      ])),
    );
  }

  Widget _option(BuildContext context, String method, String image, String title, String description) {
    final bool isSelected = _method == method;

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      child: CustomInkWell(
        onTap: () => setState(() => _method = method),
        radius: Dimensions.radiusDefault,
        child: Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(
              color: isSelected ? Theme.of(context).disabledColor.withValues(alpha: 0.25) : Colors.transparent,
            ),
          ),
          child: Row(children: [
            Image.asset(
              image, height: 40, width: 40, fit: BoxFit.contain,
              cacheWidth: ImageCacheHelper.pixels(context, 40),
            ),
            const SizedBox(width: Dimensions.paddingSizeDefault),

            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
              const SizedBox(height: 2),

              Text(description, style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
              )),
            ])),
            const SizedBox(width: Dimensions.paddingSizeDefault),

            RadioDot(isSelected: isSelected, color: _accent),
          ]),
        ),
      ),
    );
  }
}

// SUMMARY
// The sheet that asks a customer how they want their security deposit back, listing only the ways
// the platform offers them, and hands the chosen one to the caller to submit.
