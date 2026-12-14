import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/config_model.dart' show PaymentBody;
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/rental_module/common/enums/trip_status_enum.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/deposit_payment_sheet.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/status_tag.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/trip_payment_line.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/screens/taxi_payment_screen.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/string_extension.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class TripPaymentInfoView extends StatelessWidget {
  final TripDetailsModel tripDetailsModel;
  const TripPaymentInfoView({super.key, required this.tripDetailsModel});

  @override
  Widget build(BuildContext context) {
    final TripDeposit? deposit = tripDetailsModel.deposit;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      TripPaymentLine(
        label: 'trip_cost'.tr, icon: Images.moneyBillWave,
        method: _fareMethodLabel(), amount: tripDetailsModel.tripAmount ?? 0,
        tag: tripDetailsModel.paymentStatus == 'paid'
            ? StatusTag(label: 'paid'.tr, color: Colors.green) : null,
      ),

      // The deposit is held on self driven trips only, and never counts towards the fare.
      if((deposit?.amount ?? 0) > 0) ...[
        const SizedBox(height: Dimensions.paddingSizeDefault),

        TripPaymentLine(
          label: 'security_deposit'.tr, icon: Images.walletMoney,
          method: _depositMethodLabel(), amount: deposit!.payoutAmount,
          trailing: _canPayDeposit ? _needToPayButton(context) : null,
          tag: _claimTag(context),
          amountTag: deposit.hasDeduction ? _deductionTag(context, deposit.deductionAmount!) : null,
        ),

        if(deposit.hasDeduction && (deposit.deductionReason ?? '').isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeDefault),
          _deductionReasonBox(context, deposit.deductionReason!),
        ],

        if(deposit.isSettled) ...[
          const SizedBox(height: Dimensions.paddingSizeDefault),
          _refundNote(context),
        ],
      ],
    ]);
  }

  // Where the money has got to once the customer has asked for it back.
  Widget? _claimTag(BuildContext context) {
    final TripDeposit? deposit = tripDetailsModel.deposit;
    if(deposit?.isSettled ?? false) {
      return StatusTag(label: 'approved'.tr, color: Theme.of(context).disabledColor);
    }
    if(deposit?.isClaimed ?? false) {
      return StatusTag(label: 'under_review'.tr, color: Colors.orange);
    }
    return null;
  }

  Widget _deductionTag(BuildContext context, double amount) {
    return StatusTag(
      label: '${'deduct'.tr} ${PriceConverter.convertPrice(amount)}',
      color: Theme.of(context).colorScheme.error,
    );
  }

  // What was withheld is always said in the provider's own words, never summarised.
  Widget _deductionReasonBox(BuildContext context, String reason) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).colorScheme.error.withValues(alpha: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('deduct_reason'.tr, style: robotoBold.copyWith(
          fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).colorScheme.error,
        )),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

        Text(reason, style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
        )),
      ]),
    );
  }

  Widget _refundNote(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ),
      child: RichText(text: TextSpan(children: [
        TextSpan(text: '${'your_security_deposit_received_to'.tr} ', style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
        )),
        TextSpan(text: _refundDestination, style: robotoBold.copyWith(
          fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
        )),
        TextSpan(text: '. ${'please_check'.tr}', style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
        )),
      ])),
    );
  }

  // A wallet claim is credited in the app; an offline one is paid by hand to the method named.
  String get _refundDestination {
    final TripDeposit? deposit = tripDetailsModel.deposit;
    if(deposit?.claimMethod == 'wallet') {
      return 'wallet'.tr;
    }
    return deposit?.claimMethodName ?? 'wallet'.tr;
  }

  // A deposit the customer never completed can be paid again at any point before the trip starts,
  // but a cancelled trip's stays unpaid for good.
  bool get _canPayDeposit => (tripDetailsModel.deposit?.isUnpaid ?? false)
      && tripDetailsModel.tripStatus != TripStatusEnum.canceled.apiValue;

  Widget _needToPayButton(BuildContext context) {
    return CustomInkWell(
      onTap: _openDepositPaymentSheet,
      radius: Dimensions.radiusDefault,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall,
        ),
        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
        child: Text('need_to_pay'.tr, style: robotoBold.copyWith(
          fontSize: Dimensions.fontSizeSmall, color: Colors.white,
        )),
      ),
    );
  }

  void _openDepositPaymentSheet() {
    Get.bottomSheet(
      DepositPaymentSheet(selected: null, onSelected: _payDepositWith),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }

  Future<void> _payDepositWith(PaymentBody method) async {
    final String? gateway = method.getWay;
    if(gateway == null || gateway.isEmpty) {
      showCustomSnackBar('payment_failed'.tr);
      return;
    }

    final TaxiOrderController orderController = Get.find<TaxiOrderController>();
    final int tripId = tripDetailsModel.id!;

    final String? gatewayUrl = await orderController.getDepositPaymentUrl(tripId: tripId, gateway: gateway);
    if(gatewayUrl == null) {
      return;
    }

    await Get.to(() => TaxiPaymentScreen(paymentUrl: gatewayUrl, orderId: tripId, isDeposit: true));
    // The gateway decides whether the deposit is settled, so the trip is re-read rather than assumed.
    orderController.getTripDetails(tripId, willUpdate: false);
  }

  // The fare is settled after the trip ends, so one that has not been paid yet still reads as the
  // cash it is expected to be paid in.
  String _fareMethodLabel() {
    final String method = tripDetailsModel.paymentMethod ?? '';
    switch(method) {
      case '':
      case 'cash_payment':
        return 'cash_after_trip'.tr;
      case 'wallet':
        return 'wallet'.tr;
      case 'digital_payment':
        return 'digital_payment'.tr;
      case 'partial_payment':
        return 'partial_payment'.tr;
      default:
        return _gatewayName(method);
    }
  }

  String _depositMethodLabel() {
    final String method = tripDetailsModel.deposit?.paymentMethod ?? '';
    if(method.isEmpty || method == 'digital_payment') {
      return 'digital_gateway'.tr;
    }
    return method == 'wallet' ? 'wallet'.tr : _gatewayName(method);
  }

  String _gatewayName(String method) => method.toCapitalized().replaceAll('_', ' ');
}

// SUMMARY
// The payment info section on a booked trip: what the trip costs and how it is being paid, and the
// security deposit with its own method when the trip is holding one.
