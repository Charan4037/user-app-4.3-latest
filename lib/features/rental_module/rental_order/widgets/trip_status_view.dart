import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/rental_module/common/enums/trip_status_enum.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
class TripStatusView extends StatelessWidget {
  final TripDetailsModel tripDetailsModel;
  const TripStatusView({super.key, required this.tripDetailsModel});

  @override
  Widget build(BuildContext context) {
    final bool isPending = tripDetailsModel.tripStatus == TripStatusEnum.pending.name;
    final bool isConfirmed = tripDetailsModel.tripStatus == TripStatusEnum.confirmed.name;

    // For pending, confirmed, and ongoing status - show in container with row layout
    if(isPending || isConfirmed || tripDetailsModel.tripStatus == TripStatusEnum.ongoing.name) {
      return Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          // The car is wider than it is tall, so it is fitted into the square rather than cropped.
          isPending ? Image.asset(
            Images.pendingOrderDetails, height: 80, width: 80, fit: BoxFit.cover,
            cacheWidth: ImageCacheHelper.pixels(context, 80),
            cacheHeight: ImageCacheHelper.pixels(context, 80),
          ) : Image.asset(
            Images.taxiOngoingGif, height: 80, width: 80, fit: BoxFit.contain,
            cacheWidth: ImageCacheHelper.pixels(context, 80),
          ),
          const SizedBox(width: Dimensions.paddingSizeDefault),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Status Label
              Text(
                isPending ? 'pending'.tr : isConfirmed ? 'confirmed'.tr : 'trip_is_ongoing'.tr,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              // Status Message
              Text(
                isPending ? 'please_wait_for_vendor_confirmation'.tr
                    : isConfirmed ? 'driver_will_arrive_soon_to_the_pickup_location'.tr
                    : 'your_trip_is_in_progress_enjoy_your_ride'.tr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
              ),
            ]),
          ),
        ]),
      );
    }

    // For completed (unpaid), paid, and payment failed - show original layout
    final bool isCanceled = tripDetailsModel.tripStatus == TripStatusEnum.canceled.apiValue;
    // `apiValue`, not `.name`: the wire format is `payment_failed`, so comparing
    // against the enum identifier never matched and this whole branch fell
    // through to an empty SizedBox.
    final bool isPaymentFailed = tripDetailsModel.tripStatus == TripStatusEnum.paymentFailed.apiValue;
    final bool isCompleted = tripDetailsModel.tripStatus == TripStatusEnum.completed.apiValue;
    final bool isPaid = tripDetailsModel.paymentStatus == 'paid';
    final TripDeposit? deposit = tripDetailsModel.drivenBy == 'self' ? tripDetailsModel.deposit : null;
    // A self driven customer still has money held, so the card points them at claiming it back.
    final bool canClaimDeposit = deposit?.isClaimable ?? false;
    // Once the claim is in there is nothing left to ask for, so the trip simply closes off.
    final bool depositRequested = (deposit?.isClaimed ?? false) || (deposit?.isSettled ?? false);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      ),
      child: Row(children: [
        Container(
          height: 48, width: 48,
          decoration: BoxDecoration(
            // A failed payment is an error state, so it gets the error treatment
            // rather than the neutral disc a completed trip uses — a white tick
            // on light grey read as success, and was barely legible besides.
            color: isCanceled
              ? Colors.red.withValues(alpha: 0.2)
              : isPaymentFailed
                ? Theme.of(context).colorScheme.error.withValues(alpha: 0.2)
                : Theme.of(context).disabledColor.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isCanceled ? Icons.close : isPaymentFailed ? Icons.priority_high_rounded : Icons.check,
            color: isCanceled
              ? Colors.red
              : isPaymentFailed ? Theme.of(context).colorScheme.error : Colors.white,
            size: 32,
            weight: 9,
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeDefault),
        Expanded(
          child: (isCompleted && !isPaid)
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(PriceConverter.convertPrice(tripDetailsModel.tripAmount), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: Theme.of(context).textTheme.bodyLarge!.color)),
              Text(
                'arrived_complete_payment_finish_trip'.tr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                maxLines: 3, overflow: TextOverflow.ellipsis,
              ),
            ])
            : isCompleted && isPaid
              ?  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  canClaimDeposit || depositRequested ? 'trip_completed'.tr : '${tripDetailsModel.tripStatus}'.tr,
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: Theme.of(context).textTheme.bodyLarge!.color),
                  textAlign: TextAlign.center,
                ),
                Text(
                  canClaimDeposit ? 'trip_completed_claim_deposit_message'.tr
                      : depositRequested ? 'your_trip_is_completed_thank_you_for_choosing_us'.tr
                      : 'arrived_destination_pay_message'.tr,
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                  maxLines: 3, overflow: TextOverflow.ellipsis,
                ),
              ])
              // Was additionally gated on `paymentStatus == 'unpaid'`; relaxed to
              // "not paid" so the header still renders when the API leaves the
              // field null or sends another unsettled value — the same test
              // `showPayNow` uses on the screen itself.
              : isPaymentFailed && !isPaid ?  Column( crossAxisAlignment: CrossAxisAlignment.start, children: [
                 Text('payment_failed'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: Theme.of(context).colorScheme.error), textAlign: TextAlign.center,),
                Text(
                  '${'your_payment'.tr} ${'is_failed'.tr}',
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                  maxLines: 3, overflow: TextOverflow.ellipsis,
                ),
              ])
              : isCanceled ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('canceled'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: Colors.red)),

                Text(
                  'Your trip is cancelled',
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                  maxLines: 3, overflow: TextOverflow.ellipsis,
                ),
              ]) : const SizedBox(),
        ),
      ]),
    );
  }
}

// SUMMARY
// The status header on a trip's details: a pending, confirmed or ongoing trip gets its artwork
// beside what the customer is waiting for, while a completed, cancelled or payment failed trip
// gets a status disc with the amount or the reason it stopped.
