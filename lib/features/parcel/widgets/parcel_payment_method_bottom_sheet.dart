import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/features/parcel/controllers/parcel_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/checkout/controllers/checkout_controller.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/payment/widgets/offline_payment_button.dart';

class ParcelPaymentMethodBottomSheet extends StatefulWidget {
  final bool isCashOnDeliveryActive;
  final bool isDigitalPaymentActive;
  final bool isOfflinePaymentActive;
  final double totalPrice;
  final bool canPayWallet;
  const ParcelPaymentMethodBottomSheet({super.key, required this.isCashOnDeliveryActive, required this.isDigitalPaymentActive,
    required this.totalPrice, required this.isOfflinePaymentActive, this.canPayWallet = true});

  @override
  State<ParcelPaymentMethodBottomSheet> createState() => _ParcelPaymentMethodBottomSheetState();
}

class _ParcelPaymentMethodBottomSheetState extends State<ParcelPaymentMethodBottomSheet> {
  final JustTheController tooltipController = JustTheController();
  bool showChangeAmount = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 550,
      child: GetBuilder<ParcelController>(builder: (parcelController) {

        return Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          decoration: BoxDecoration(
            color: ProfileTokens.of(context).dialogSurface,
            borderRadius: BorderRadius.vertical(top: const Radius.circular(Dimensions.radiusExtraLarge + 4), bottom: Radius.circular(ResponsiveHelper.isDesktop(context) ? Dimensions.radiusLarge : 0)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            ResponsiveHelper.isDesktop(context) ? Align(
              alignment: Alignment.topRight,
              child: InkWell(
                onTap: () => Get.back(),
                child: Container(
                  height: 30, width: 30,
                  margin: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(50)),
                  child: const Icon(Icons.clear),
                ),
              ),
            ) : Align(
              alignment: Alignment.center,
              child: Container(
                height: 5, width: 40,
                margin: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            Text('choose_payment_method'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: ProfileTokens.of(context).text)),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
                child: Column(
                  children: [

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault + 2),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
                          ProfileTokens.of(context).headerColor,
                          Color.lerp(ProfileTokens.of(context).headerColor, Colors.black, 0.3)!,
                        ]),
                        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                      ),
                      child: Column(children: [
                        Text('total_bill'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white.withValues(alpha: 0.85))),
                        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                        Text(PriceConverter.convertPrice(widget.totalPrice), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtremeLarge, color: Colors.white)),
                      ]),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeDefault),

                    walletView(parcelController),

                    widget.isCashOnDeliveryActive ? paymentButtonView(
                      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                      title: 'cash_on_delivery'.tr,
                      isSelected: parcelController.paymentIndex == 0,
                      onTap: (){
                        parcelController.setPaymentIndex(0, true);
                      },
                    ) : const SizedBox(),

                    widget.isDigitalPaymentActive && Get.find<SplashController>().configModel!.activePaymentMethodList!.isNotEmpty ? Container(
                      decoration: ProfileTokens.of(context).cardDecoration().copyWith(color: ProfileTokens.of(context).fieldFill),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                            child: Text('pay_via_online'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: ProfileTokens.of(context).text)),
                          ),

                          ListView.builder(
                            itemCount: Get.find<SplashController>().configModel!.activePaymentMethodList!.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index){
                              bool isSelected = parcelController.paymentIndex == 2 && Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay! == parcelController.digitalPaymentName;

                              return paymentButtonView(
                                padding: EdgeInsets.only(bottom: index == Get.find<SplashController>().configModel!.activePaymentMethodList!.length - 1 ? 0 : Dimensions.paddingSizeSmall),
                                onTap: () {
                                  parcelController.setPaymentIndex(2, true);
                                  parcelController.changeDigitalPaymentName(Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay!);
                                },
                                title: Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayTitle!,
                                isSelected: isSelected,
                                image: Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayImageFullUrl,
                              );
                            },
                          ),
                        ],
                      ),
                    ) : const SizedBox(),
                    const SizedBox(height: Dimensions.paddingSizeDefault),

                    widget.isOfflinePaymentActive ? OfflinePaymentButton(
                      isSelected: parcelController.paymentIndex == 3,
                      offlineMethodList: parcelController.offlineMethodList,
                      isOfflinePaymentActive: widget.isOfflinePaymentActive,
                      onTap: () {
                        parcelController.setPaymentIndex(3, true);
                      },
                      checkoutController: Get.find<CheckoutController>(), tooltipController: tooltipController,
                      disablePayment: false, forParcel: true,
                    ) : const SizedBox(),
                  ],
                ),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: Dimensions.paddingSizeLarge),
                child: GetBuilder<OrderController>(
                  builder: (orderController) {
                    return CustomButton(
                      buttonText: 'proceed'.tr,
                      onPressed: () {
                        Get.back();
                      },
                    );
                  }
                ),
              ),
            ),

          ]),
        );
      }),
    );
  }

  Widget paymentButtonView({required String title, String? image, required bool isSelected, required Function? onTap, bool isDigitalPayment = false, required EdgeInsetsGeometry padding}) {
    final ProfileTokens tokens = ProfileTokens.of(context);
    final Color brand = Theme.of(context).primaryColor;

    return Padding(
      padding: padding,
      child: InkWell(
        onTap: onTap as void Function()?,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? brand.withValues(alpha: tokens.dark ? 0.18 : 0.07) : tokens.fieldFill,
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2),
            border: Border.all(color: isSelected ? brand : tokens.cardBorder, width: isSelected ? 1.5 : 1),
          ),
          margin: image != null ? const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, 0, Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall) : null,
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Row(children: [

            image != null ? CustomImage(
              height: 18, fit: BoxFit.contain,
              image: image,
              cacheWidth: ImageCacheHelper.pixels(context, 50),
            ) : const SizedBox(),
            SizedBox(width: image != null ? Dimensions.paddingSizeSmall : 0),

            Expanded(
              child: Text(
                title,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: tokens.text),
              ),
            ),

            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              size: 22,
              color: isSelected ? brand : tokens.chevron,
            ),

          ]),
        ),
      ),
    );
  }

  Widget walletView(ParcelController parcelController) {
    double walletBalance = Get.find<ProfileController>().userInfoModel?.walletBalance??0;
    double balance = 0;
    if(!widget.canPayWallet || (walletBalance <= 0 || walletBalance < widget.totalPrice)) {
      return const SizedBox();
    }
    if(walletBalance > widget.totalPrice && parcelController.paymentIndex == 1) {
      balance = walletBalance - widget.totalPrice;
    }
    bool isWalletSelected = parcelController.paymentIndex == 1;

    return Get.find<SplashController>().configModel!.customerWalletStatus == 1
        && Get.find<ProfileController>().userInfoModel != null && (parcelController.distance != -1)
        && Get.find<ProfileController>().userInfoModel!.walletBalance! > 0 ? Column(children: [
      Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
        decoration: ProfileTokens.of(context).cardDecoration().copyWith(color: ProfileTokens.of(context).fieldFill),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Text(isWalletSelected ? 'wallet_remaining_balance'.tr : 'wallet_balance'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: ProfileTokens.of(context).textSecondary)),

            Row(children: [
              Text(
                PriceConverter.convertPrice(isWalletSelected ? balance : walletBalance),
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: ProfileTokens.of(context).text),
              ),

              Text(
                isWalletSelected ? ' (${'applied'.tr})' : '',
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).primaryColor),
              ),
            ])
          ]),

          CustomInkWell(
            onTap: () {
              if(isWalletSelected) {
                parcelController.setPaymentIndex(-1, true);
              } else {
                parcelController.setPaymentIndex(1, true);
              }
            },
            radius: 5,
            child: isWalletSelected ? const Icon(Icons.clear, color: Colors.red) : Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge), color: Theme.of(context).primaryColor),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: Dimensions.paddingSizeLarge),
              child: Text('apply'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white)),
            ),
          ),
        ]),
      ),

      if(isWalletSelected)
        Container(
          margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            color: ProfileTokens.of(context).fieldFill,
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

            Text('paid_by_wallet'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
            Text(PriceConverter.convertPrice(widget.totalPrice), style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraLarge))

          ]),
        ),

    ]) : const SizedBox();
  }

}

// SUMMARY
// Bottom sheet for picking how a parcel is paid: a total-bill banner, wallet, cash on delivery, online gateways and offline payment as selectable option cards.
