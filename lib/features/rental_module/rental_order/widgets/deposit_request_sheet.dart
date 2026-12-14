import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/rental_module/common/models/deposit_claim_model.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/deposit_sheet_shell.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DepositRequestSheet extends StatelessWidget {
  final DepositClaimModel claim;
  const DepositRequestSheet({super.key, required this.claim});

  @override
  Widget build(BuildContext context) {
    return DepositSheetShell(child: SingleChildScrollView(
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        Center(child: Container(
          height: 64, width: 64,
          decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
          child: const Icon(Icons.check, color: Colors.white, size: 38),
        )),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Text(
          'deposit_request_submitted'.tr, textAlign: TextAlign.center,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Text(
          PriceConverter.convertPrice(claim.amount ?? 0, forTaxi: true), textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeOverLarge), textDirection: TextDirection.ltr,
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Divider(height: 1, thickness: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        if(_claimedAt != null)
          Text(
            '${'time'.tr} : ${DateConverter.tripDateTimeLabel(_claimedAt!)}', textAlign: TextAlign.center,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
          ),
        const SizedBox(height: Dimensions.paddingSizeExtraOverLarge),

        Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            color: Get.isDarkMode
                ? Theme.of(context).disabledColor.withValues(alpha: 0.12) : const Color(0xFFEDF2FE),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          ),
          child: Text(
            _reviewNote,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
        ),
      ]),
    ));
  }

  DateTime? get _claimedAt {
    final String? claimedAt = claim.claimedAt;
    return claimedAt == null || claimedAt.isEmpty ? null : DateConverter.dateTimeStringToDate(claimedAt);
  }

  // How long the review takes is an admin setting the platform may not have set at all.
  String get _reviewNote {
    final String waitingNote = claim.processingDays == null
        ? '' : ' ${'it_may_take_up_to'.tr} ${claim.processingDays} ${'days_to_process'.tr}';
    return '${'your_security_deposit_claim_is_under_review'.tr}$waitingNote'
        ' ${'we_will_notify_you_once_your_request_has_been_approved_or_rejected'.tr}';
  }
}

// SUMMARY
// The full height sheet shown after a customer asks for their security deposit back: the amount
// claimed, when it was claimed and how long the review may take.
