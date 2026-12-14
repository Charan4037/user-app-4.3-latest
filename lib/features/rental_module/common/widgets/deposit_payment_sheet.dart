import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/config_model.dart' show PaymentBody;
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/radio_dot.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DepositPaymentSheet extends StatefulWidget {
  const DepositPaymentSheet({super.key, required this.selected, required this.onSelected});

  final PaymentBody? selected;
  final ValueChanged<PaymentBody> onSelected;

  @override
  State<DepositPaymentSheet> createState() => _DepositPaymentSheetState();
}

class _DepositPaymentSheetState extends State<DepositPaymentSheet> {
  late PaymentBody? _selected = widget.selected;

  @override
  Widget build(BuildContext context) {
    final List<PaymentBody> methods = Get.find<SplashController>().configModel?.activePaymentMethodList ?? <PaymentBody>[];

    return Container(
      height: MediaQuery.sizeOf(context).height,
      color: Theme.of(context).cardColor,
      // The sheet route strips the top inset from its MediaQuery, so the status bar is read from the view.
      padding: EdgeInsets.only(top: MediaQueryData.fromView(View.of(context)).padding.top),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Row(children: [
            Expanded(child: Text(
              'security_deposit_payment_methods'.tr,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
            )),

            InkWell(
              onTap: () => Get.back(),
              customBorder: const CircleBorder(),
              child: Container(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
            ),
          ]),
        ),
        Divider(height: 1, thickness: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),

        Expanded(child: methods.isEmpty
            ? Center(child: Text(
                'no_payment_method_available'.tr,
                style: robotoRegular.copyWith(color: Theme.of(context).disabledColor),
              ))
            : ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                itemCount: methods.length,
                separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.15)),
                itemBuilder: (_, int index) => _methodRow(context, methods[index]),
              ),
        ),

        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: SafeArea(top: false, child: CustomButton(
            buttonText: 'confirm_payment_method'.tr,
            radius: Dimensions.radiusDefault,
            onPressed: _selected == null ? null : () {
              Get.back();
              widget.onSelected(_selected!);
            },
          )),
        ),
      ]),
    );
  }

  Widget _methodRow(BuildContext context, PaymentBody method) {
    final bool isSelected = method.getWay == _selected?.getWay;

    return CustomInkWell(
      onTap: () => setState(() => _selected = method),
      radius: Dimensions.radiusSmall,
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
      child: Row(children: [
        CustomImage(
          image: method.getWayImageFullUrl ?? '', height: 26, fit: BoxFit.contain,
          cacheHeight: ImageCacheHelper.pixels(context, 26),
        ),
        const SizedBox(width: Dimensions.paddingSizeDefault),

        Expanded(child: Text(
          method.getWayTitle ?? method.getWay ?? '',
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: isSelected
              ? robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)
              : robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
        )),

        RadioDot(isSelected: isSelected),
      ]),
    );
  }
}

// SUMMARY
// Full height sheet listing the platform's active payment gateways so the customer can choose which
// one a self driven security deposit is paid through, at checkout or when settling an unpaid one.
