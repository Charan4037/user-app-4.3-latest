import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/payment/controllers/payment_controller.dart';
import 'package:sixam_mart/features/payment/domain/models/offline_method_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/deposit_claim_model.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/deposit_request_sheet.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/deposit_sheet_shell.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DepositOfflineRequestSheet extends StatefulWidget {
  final int tripId;
  final double amount;
  const DepositOfflineRequestSheet({super.key, required this.tripId, required this.amount});

  @override
  State<DepositOfflineRequestSheet> createState() => _DepositOfflineRequestSheetState();
}

class _DepositOfflineRequestSheetState extends State<DepositOfflineRequestSheet> {
  String? _countryDialCode = CountryCode.fromCountryCode(
    Get.find<SplashController>().configModel?.country ?? '',
  ).dialCode ?? Get.find<LocalizationController>().locale.countryCode;

  @override
  void initState() {
    super.initState();
    _loadMethods();
  }

  // The same list and per-method field controllers the offline payment screen fills in.
  Future<void> _loadMethods() async {
    final PaymentController paymentController = Get.find<PaymentController>();
    await paymentController.getOfflineMethodList();

    if(paymentController.offlineMethodList?.isNotEmpty ?? false) {
      paymentController.selectOfflineBank(0, canUpdate: false);
      paymentController.changesMethod();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PaymentController>(builder: (PaymentController paymentController) {
      final List<OfflineMethodModel> methods = paymentController.offlineMethodList ?? <OfflineMethodModel>[];
      if(methods.isEmpty) {
        return DepositSheetShell(child: Center(
          child: paymentController.offlineMethodList == null
              ? const CircularProgressIndicator()
              : Text('no_payment_method_available'.tr, style: robotoRegular.copyWith(color: Theme.of(context).disabledColor)),
        ));
      }

      final List<MethodInformations> fields = methods[paymentController.selectedOfflineBankIndex].methodInformations ?? <MethodInformations>[];

      return DepositSheetShell(
        bottom: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: SafeArea(top: false, child: GetBuilder<TaxiOrderController>(
            builder: (TaxiOrderController orderController) => CustomButton(
              buttonText: 'submit_request'.tr,
              color: Colors.green,
              radius: Dimensions.radiusDefault,
              isLoading: orderController.isLoading,
              onPressed: () => _submit(paymentController, methods, fields),
            ),
          )),
        ),

        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
              decoration: BoxDecoration(
                color: Theme.of(context).disabledColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              ),
              child: Column(children: [
                Text(
                  PriceConverter.convertPrice(widget.amount, forTaxi: true),
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeOverLarge), textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                Text('total_security_deposit_amount'.tr, style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
                )),
              ]),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraLarge),

            Text('choose_how_to_get'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            Text('payment_method'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            _methodDropdown(context, paymentController, methods),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            ...fields.asMap().entries.map((MapEntry<int, MethodInformations> entry) =>
                _field(context, paymentController, entry.key, entry.value, fields.length)),
          ]),
        ),
      );
    });
  }

  Widget _methodDropdown(BuildContext context, PaymentController paymentController, List<OfflineMethodModel> methods) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
      ),
      child: DropdownButtonHideUnderline(child: DropdownButton<int>(
        value: paymentController.selectedOfflineBankIndex,
        isExpanded: true,
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
        icon: Icon(Icons.keyboard_arrow_down, color: Theme.of(context).disabledColor),
        items: methods.asMap().entries.map((MapEntry<int, OfflineMethodModel> entry) => DropdownMenuItem<int>(
          value: entry.key,
          child: Text(entry.value.methodName ?? '', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
        )).toList(),
        onChanged: (int? index) {
          if(index == null) {
            return;
          }
          // Each method asks for its own fields, so the controllers are rebuilt with it.
          paymentController.selectOfflineBank(index, canUpdate: false);
          paymentController.changesMethod();
        },
      )),
    );
  }

  Widget _field(BuildContext context, PaymentController paymentController, int index, MethodInformations info, int total) {
    if(index >= paymentController.informationControllerList.length) {
      return const SizedBox();
    }
    final bool isPhone = (info.customerInput ?? '').toLowerCase().contains('phone');

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      child: CustomTextField(
        titleText: info.customerPlaceholder ?? '',
        labelText: info.customerPlaceholder ?? '',
        required: info.isRequired ?? false,
        controller: paymentController.informationControllerList[index],
        focusNode: paymentController.informationFocusList[index],
        nextFocus: index < total - 1 ? paymentController.informationFocusList[index + 1] : null,
        inputAction: index < total - 1 ? TextInputAction.next : TextInputAction.done,
        inputType: isPhone ? TextInputType.phone : TextInputType.text,
        isPhone: isPhone,
        countryDialCode: isPhone ? _countryDialCode : null,
        onCountryChanged: (CountryCode countryCode) => _countryDialCode = countryCode.dialCode,
      ),
    );
  }

  Future<void> _submit(PaymentController paymentController, List<OfflineMethodModel> methods, List<MethodInformations> fields) async {
    final Map<String, String> offlineInfo = <String, String>{};

    for(int index = 0; index < fields.length; index++) {
      final String value = paymentController.informationControllerList[index].text.trim();
      if((fields[index].isRequired ?? false) && value.isEmpty) {
        showCustomSnackBar(fields[index].customerPlaceholder ?? '');
        return;
      }
      if(value.isNotEmpty) {
        final bool isPhone = (fields[index].customerInput ?? '').toLowerCase().contains('phone');
        offlineInfo[fields[index].customerInput!] = isPhone ? '${_countryDialCode ?? ''}$value' : value;
      }
    }

    final DepositClaimModel? claim = await Get.find<TaxiOrderController>().claimDeposit(
      tripId: widget.tripId, method: 'offline',
      offlineMethodId: methods[paymentController.selectedOfflineBankIndex].id,
      offlineInfo: offlineInfo,
    );
    if(claim == null) {
      return;
    }

    Get.back();
    Get.bottomSheet(
      DepositRequestSheet(claim: claim),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }
}

// SUMMARY
// The offline side of a security deposit request: the amount being claimed, the payout method the
// customer picks and that method's own fields, submitted as the claim's offline information.
