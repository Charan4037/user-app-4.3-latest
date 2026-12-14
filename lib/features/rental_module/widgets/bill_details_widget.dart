import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/controllers/taxi_cart_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/common/widgets/custom_tool_tip_widget.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class BillDetailsWidget extends StatefulWidget {
  final double tripCost;
  final double tripDiscountCost;
  final double couponDiscountCost;
  final double vat;
  final double serviceFee;
  final bool? taxInclude;
  final double? taxPercent;
  final double proDiscount;
  final String? couponType;
  final double securityDeposit;
  final double stayCharge;
  final double total;
  const BillDetailsWidget({
    super.key, required this.tripCost, required this.tripDiscountCost, required this.couponDiscountCost,
    required this.vat, required this.serviceFee, required this.total,
    this.taxInclude = false, this.taxPercent = 0, this.proDiscount = 0, this.couponType,
    this.securityDeposit = 0, this.stayCharge = 0,
  });

  @override
  State<BillDetailsWidget> createState() => _BillDetailsWidgetState();
}

class _BillDetailsWidgetState extends State<BillDetailsWidget> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final TaxiCartController cartController = Get.find<TaxiCartController>();
    final bool showVat = cartController.taxIncluded != null && !widget.taxInclude! && cartController.tripTax != 0;
    final bool showServiceFee = Get.find<SplashController>().configModel!.additionalChargeStatus!;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
          child: Row(children: [
            Expanded(child: Text('billing_summary'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),

            Icon(_expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 24, color: Theme.of(context).textTheme.bodyLarge?.color),
          ]),
        ),
      ),

      if(_expanded)
        Padding(
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
          child: Column(spacing: Dimensions.paddingSizeSmall, children: [

            _line(context, label: Text('trip_cost'.tr, style: _labelStyle(context)),
                value: PriceConverter.convertPrice(widget.tripCost), strong: true),

            if(widget.stayCharge > 0)
              _line(context, label: Text('stay_charge'.tr, style: _labelStyle(context)),
                  value: '(+) ${PriceConverter.convertPrice(widget.stayCharge)}'),

            if(widget.tripDiscountCost > 0)
              _line(context, label: Text('trip_discount'.tr, style: _labelStyle(context)),
                  value: '(-) ${PriceConverter.convertPrice(widget.tripDiscountCost)}'),

            if(widget.couponDiscountCost > 0)
              _line(context, label: Text((widget.couponType == 'pro_customer' ? 'coupon_discount_pro' : 'coupon_discount').tr, style: _labelStyle(context)),
                  value: '(-) ${PriceConverter.convertPrice(widget.couponDiscountCost)}'),

            if(widget.proDiscount > 0)
              _line(context, label: Text('discount_pro'.tr, style: _labelStyle(context)),
                  value: '(-) ${PriceConverter.convertPrice(widget.proDiscount)}'),

            if(showVat)
              _line(context, label: Text('vat_tax'.tr, style: _labelStyle(context)),
                  value: '(+) ${PriceConverter.convertPrice(widget.vat)}'),

            if(showServiceFee)
              _line(context,
                label: Text(
                  Get.find<SplashController>().configModel!.additionalChargeName!, style: _labelStyle(context),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
                value: '(+) ${PriceConverter.convertPrice(widget.serviceFee)}',
              ),
          ]),
        ),

      Padding(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
        child: Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.7)),
      ),

      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('total'.tr, style: robotoBold.copyWith(
          fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.65),
        )),
        Text(
          PriceConverter.convertPrice(widget.total),
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge), textDirection: TextDirection.ltr,
        ),
      ]),

      // Held for a self driven trip rather than charged for it, so it sits under the total and not in it.
      if(_expanded && widget.securityDeposit > 0)
        Padding(
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
          child: _line(context,
            label: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('security_deposit'.tr, style: _labelStyle(context)),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),

              CustomToolTip(
                message: 'security_deposit_is_refundable_after_the_trip'.tr,
                size: Dimensions.fontSizeLarge,
                preferredDirection: AxisDirection.up,
                iconColor: Theme.of(context).disabledColor,
              ),
            ]),
            value: '(+) ${PriceConverter.convertPrice(widget.securityDeposit)}',
          ),
        ),
    ]);
  }

  TextStyle _labelStyle(BuildContext context) {
    return robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.6));
  }

  Widget _line(BuildContext context, {required Widget label, required String value, bool strong = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Flexible(child: label),
      const SizedBox(width: Dimensions.paddingSizeSmall),

      Text(
        value, textDirection: TextDirection.ltr,
        style: (strong ? robotoBold : robotoRegular).copyWith(fontSize: Dimensions.fontSizeDefault),
      ),
    ]);
  }
}

// SUMMARY
// Rental billing summary on checkout. A collapsible list of trip cost, a round trip's stay charge, the trip, coupon
// and Pro discounts, VAT and the service fee, with the total always shown beneath and a self driven trip's
// refundable security deposit listed under it.
