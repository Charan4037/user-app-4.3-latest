import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/custom_loader.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/helper/shallow_route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class ZoneWarningDialog extends StatelessWidget {
  final String title;
  final String? description;
  final Function()? onPressed;
  final String? buttonText;
  const ZoneWarningDialog({super.key, required this.title, this.description, this.onPressed, this.buttonText});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return DialogFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: InkWell(
            onTap: Get.back,
            customBorder: const CircleBorder(),
            child: Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall), child: Icon(Icons.close, color: t.textMuted)),
          ),
        ),

        const DialogBadge(asset: Images.zoneLocation),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Text(title, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text)),

        if(description != null) Padding(
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
          child: Text(description!, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.textSecondary)),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        DialogButtons(
          primaryText: buttonText ?? 'ok'.tr,
          onPrimary: onPressed ?? () async {
            Get.back();
            Get.dialog(const CustomLoaderWidget());
            await Get.find<SplashController>().setModule(null);
            AddressHelper.clearAddressFromSharedPref();
            ShallowRouterHelper.updateParameter('module', '');
            Future.delayed(const Duration(milliseconds: 500), () {
              Get.offAllNamed(RouteHelper.getInitialRoute(moduleId: 'null'));
            });
          },
        ),
      ]),
    );
  }
}

// SUMMARY
// Dialog warning that the chosen place is outside the service zone, with a close button and one action button that
// by default clears the saved address and module and returns to the start page.
