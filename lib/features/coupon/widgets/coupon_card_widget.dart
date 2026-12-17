import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart/common/widgets/profile_icon_tile_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/coupon/domain/models/coupon_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/module_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class CouponCardWidget extends StatelessWidget {
  final CouponModel coupon;
  final int index;
  final List<JustTheController>? toolTipController;
  final Color? color;
  const CouponCardWidget({super.key, required this.coupon, required this.index, this.toolTipController, this.color});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final String currency = Get.find<SplashController>().configModel!.currencySymbol!;
    final bool isFreeDelivery = coupon.couponType == 'free_delivery';
    final String appliesTo = coupon.store != null
        ? (coupon.couponType == 'store_wise' ? '${'on'.tr} ${coupon.data}' : coupon.couponType == 'default' ? '${coupon.store!.name}' : '')
        : coupon.couponType == 'store_wise' ? '${'on'.tr} ${coupon.data}'
        : (Get.find<SplashController>().module?.moduleName == 'Rental' || ModuleHelper.isBookingModule()) ? 'on_all_provider'.tr : 'on_all_store'.tr;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: t.cardDecoration(),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

          Expanded(
            flex: 4,
            child: Container(
              color: t.brand.withValues(alpha: t.dark ? 0.16 : 0.08),
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: Stack(children: [
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      ProfileIconTile(
                        asset: coupon.discountType == 'percent' ? Images.percentCouponOffer : isFreeDelivery ? Images.freeDelivery : Images.money,
                        size: 40,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      Text(
                        isFreeDelivery ? 'free_delivery'.tr : '${coupon.discount}${coupon.discountType == 'percent' ? '%' : currency} ${'off'.tr}',
                        textDirection: isFreeDelivery ? null : TextDirection.ltr,
                        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.text),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: Text(
                          appliesTo, textAlign: TextAlign.center,
                          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: t.textMuted),
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ]),
                  ),
                ),

                if(coupon.couponType == 'pro_customer') Positioned.directional(
                  textDirection: Directionality.of(context),
                  top: 0, start: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Color(0xFFB57BEE), shape: BoxShape.circle),
                    child: Image.asset(Images.proPlanCrown, height: 14, width: 14, color: Colors.white),
                  ),
                ),
              ]),
            ),
          ),

          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

                    JustTheTooltip(
                      backgroundColor: t.dark ? Colors.white : Colors.black87,
                      controller: toolTipController?[index],
                      preferredDirection: AxisDirection.up,
                      tailLength: 14,
                      tailBaseWidth: 20,
                      triggerMode: TooltipTriggerMode.manual,
                      content: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('${'code_copied'.tr} !', style: robotoRegular.copyWith(color: t.dark ? Colors.black : Colors.white)),
                      ),
                      child: DottedBorder(
                        options: RoundedRectDottedBorderOptions(
                          color: t.brand,
                          strokeWidth: 1,
                          strokeCap: StrokeCap.butt,
                          dashPattern: const [5, 4],
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeExtraSmall),
                          radius: const Radius.circular(Dimensions.radiusDefault),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text('${coupon.code}', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.brand), maxLines: 1),
                          const SizedBox(width: Dimensions.paddingSizeSmall),

                          Icon(Icons.copy_rounded, color: t.brand, size: 18),
                        ]),
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),

                    Text(
                      '${DateConverter.stringDateTimeToDate(coupon.startDate!)} - ${DateConverter.stringDateTimeToDate(coupon.expireDate!)}',
                      style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textSecondary), maxLines: 1,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                    _DetailLine(label: 'min_purchase'.tr, value: PriceConverter.convertPrice(coupon.minPurchase)),

                    if(coupon.maxDiscount! > 0) _DetailLine(label: 'max_discount'.tr, value: PriceConverter.convertPrice(coupon.maxDiscount)),

                  ]),
                ),
              ),
            ),
          ),

        ]),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  const _DetailLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text('$label  ', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted), maxLines: 1),

      Text(value, textDirection: TextDirection.ltr, style: robotoSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.text), maxLines: 1),
    ]);
  }
}

// SUMMARY
// Coupon card used in the coupon list and the checkout coupon sheets. Shows the discount and where it applies on a
// tinted panel, with the copyable code, validity dates, minimum purchase and maximum discount beside it.
