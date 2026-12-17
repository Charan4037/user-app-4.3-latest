import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/wallet/controllers/wallet_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class AddFundDialogueWidget extends StatefulWidget {
  const AddFundDialogueWidget({super.key});

  @override
  State<AddFundDialogueWidget> createState() => _AddFundDialogueWidgetState();
}

class _AddFundDialogueWidgetState extends State<AddFundDialogueWidget> {
  final TextEditingController inputAmountController = TextEditingController();
  final FocusNode focusNode = FocusNode();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    Get.find<WalletController>().isTextFieldEmpty('', isUpdate: false);
    Get.find<WalletController>().changeDigitalPaymentName('', isUpdate: false);

    if(Get.find<SplashController>().configModel!.activePaymentMethodList!.length == 1){
      Get.find<WalletController>().changeDigitalPaymentName(Get.find<SplashController>().configModel!.activePaymentMethodList!.first.getWay!, isUpdate: false);
    }

  }

  @override
  void dispose() {
    scrollController.dispose();
    inputAmountController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(mainAxisSize: MainAxisSize.min, children: [

      Align(
        alignment: Alignment.topRight,
        child: InkWell(
          onTap: (){
            Get.back();
          },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.dialogSurface,
              border: Border.all(color: t.dialogBorder),
            ),
            padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
            child: Icon(Icons.clear, color: t.text, size: 20),
          ),
        ),
      ),
      const SizedBox(height: Dimensions.paddingSizeSmall),

      GetBuilder<WalletController>(builder: (walletController) {
        final double availableHeight = context.height - MediaQuery.viewInsetsOf(context).bottom;
        final double maxCardHeight = availableHeight * 0.7;
        final double preferredMinHeight = context.height * 0.34;

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge * 1.2),
            color: t.dialogSurface,
            border: Border.all(color: t.dialogBorder),
          ),
          width: context.width * 0.9,
          constraints: BoxConstraints(
            minHeight: preferredMinHeight < maxCardHeight ? preferredMinHeight : maxCardHeight,
            maxHeight: maxCardHeight,
          ),
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('add_fund_to_wallet'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text)),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Text('add_fund_form_secured_digital_payment_gateways'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            CustomTextField(
              hintText: 'enter_amount'.tr,
              titleText: 'enter_amount'.tr,
              showLabelText: false,
              inputType: TextInputType.number,
              focusNode: focusNode,
              inputAction: TextInputAction.done,
              controller: inputAmountController,
              textAlign: TextAlign.center,
              isAmount: true,
              onChanged: (String value){
                _checkFormatters(value);
                try{
                  if(double.parse(value) > 0){
                    walletController.isTextFieldEmpty(value);
                  }
                }catch(e) {
                  walletController.isTextFieldEmpty('');
                }
              },
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            Flexible(
              child: RichText(
                text: TextSpan(children: [
                  TextSpan(text: 'choose_payment_method'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.text)),
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: 'faster_and_secure_way_to_pay_bill'.tr,
                    style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
                  ),
                ]),
              ),
            ),

            Flexible(
              child: Scrollbar(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [

                    const SizedBox(height: Dimensions.paddingSizeSmall),

                    ListView.builder(
                      itemCount: Get.find<SplashController>().configModel!.activePaymentMethodList!.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index){
                        bool isSelected = Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay! == walletController.digitalPaymentName;
                        return InkWell(
                          onTap: (){
                            walletController.changeDigitalPaymentName(Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWay!);
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                            decoration: BoxDecoration(
                              color: isSelected ? t.brand.withValues(alpha: 0.08) : Colors.transparent,
                              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                              border: Border.all(color: isSelected ? t.brand : t.cardBorder, width: isSelected ? 1.5 : 1),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeDefault),
                            child: Row(children: [
                              Container(
                                height: 20, width: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle, color: isSelected ? t.brand : Colors.transparent,
                                  border: Border.all(color: isSelected ? t.brand : t.chevron, width: 1.5),
                                ),
                                child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
                              ),
                              const SizedBox(width: Dimensions.paddingSizeDefault),

                              CustomImage(
                                height: 20, width: 30, fit: BoxFit.contain,
                                image: '${Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayImageFullUrl}',
                              ),
                              const SizedBox(width: Dimensions.paddingSizeSmall),

                              Text(
                                Get.find<SplashController>().configModel!.activePaymentMethodList![index].getWayTitle!,
                                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text),
                              ),
                            ]),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),

                  ]),
                ),
              ),
            ),

            CustomButton(
              radius: Dimensions.radiusExtraLarge * 2,
              buttonText: 'add_fund'.tr,
              isLoading: walletController.isLoading,
              onPressed: () => _onAddFundButtonClicked(walletController),
            ),

          ]),
        );
      }),
    ]);
  }

  void _checkFormatters(String value) {
    String test = value;
    if(value.contains('-')) {
      test = value.replaceAll('-', '');
    } else if(value.contains(' ')) {
      test = value.replaceAll(' ', '');
    } else if(value.contains(',')) {
      test = value.replaceAll(',', '');
    } else {
      test = value;
    }
    setState(() {
      inputAmountController.text = test;
      inputAmountController.selection = TextSelection.fromPosition(
        TextPosition(offset: test.length),
      );
    });
  }

  void _onAddFundButtonClicked(WalletController walletController) {
    if(inputAmountController.text.isEmpty){
      showCustomSnackBar('please_provide_transfer_amount'.tr);
    }else if(inputAmountController.text == '0'){
      showCustomSnackBar('you_can_not_add_zero_amount_in_wallet'.tr);
    }else if(walletController.digitalPaymentName == ''){
      showCustomSnackBar('please_select_payment_method'.tr);
    }else{
      double amount = double.parse(inputAmountController.text.replaceAll(Get.find<SplashController>().configModel!.currencySymbol!, ''));
      walletController.addFundToWallet(amount, walletController.digitalPaymentName!);
    }
  }
}

// SUMMARY
// Add-fund dialog for the wallet. Holds the amount field and the list of active digital
// payment gateways, sizes itself to the room left above the keyboard, and sends the
// chosen amount and gateway to the wallet controller.
