import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';

class PaymentFailedDialog extends StatelessWidget {
  final String? orderID;
  final String? orderType;
  final double? orderAmount;
  final double? maxCodOrderAmount;
  final bool? isCashOnDelivery;
  final String guestId;
  const PaymentFailedDialog({super.key, required this.orderID, required this.maxCodOrderAmount, required this.orderAmount, required this.orderType, required this.isCashOnDelivery, required this.guestId});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color danger = Theme.of(context).colorScheme.error;

    return DialogFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        DialogBadge(icon: Icons.error_outline_rounded, color: danger),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Text(
          'are_you_agree_with_this_order_fail'.tr, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Text('if_you_do_not_pay'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.textSecondary), textAlign: TextAlign.center),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        GetBuilder<OrderController>(builder: (orderController) {
          return !orderController.isLoading ? Column(children: [
            if(isCashOnDelivery!) ...[
              DialogButtons(
                primaryText: 'switch_to_cash_on_delivery'.tr,
                onPrimary: () {
                  if((((maxCodOrderAmount != null && orderAmount! < maxCodOrderAmount!) || maxCodOrderAmount == null || maxCodOrderAmount == 0) && orderType != 'parcel') || orderType == 'parcel'){
                    orderController.switchToCOD(orderID, guestId: guestId.isNotEmpty ? guestId : null).then((success){
                      if(success){
                        double total = ((orderAmount! / 100) * Get.find<SplashController>().configModel!.loyaltyPointItemPurchasePoint!);
                        if(AuthHelper.isLoggedIn()) {
                          Get.find<AuthController>().saveEarningPoint(total.toStringAsFixed(0));
                        }
                        Get.offAllNamed(RouteHelper.getInitialRoute());
                      }
                    });
                  }else{
                    if(Get.isDialogOpen!) {
                      Get.back();
                    }
                    showCustomSnackBar('${'you_cant_order_more_then'.tr} ${PriceConverter.convertPrice(maxCodOrderAmount)} ${'in_cash_on_delivery'.tr}');
                  }
                },
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
            ],

            DialogButtons(
              primaryText: 'cancel_order'.tr,
              primaryColor: danger,
              onPrimary: () {
                Get.find<OrderController>().cancelOrder(orderID: int.parse(orderID!), reason: 'Digital payment issue', isParcel: false, guestId: guestId.isNotEmpty ? guestId : null).then((success) {
                  if(success){
                    Get.offAllNamed(RouteHelper.getInitialRoute());
                  }
                });
              },
            ),
          ]) : const Center(child: CircularProgressIndicator());
        }),
      ]),
    );
  }
}

// SUMMARY
// Dialog shown when an online payment fails. Lets the customer switch the order to cash on delivery when allowed or
// cancel the order.
