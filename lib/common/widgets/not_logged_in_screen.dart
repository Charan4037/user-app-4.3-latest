import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/auth/widgets/auth_dialog_widget.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/footer_view.dart';

class NotLoggedInScreen extends StatelessWidget {
  final Function(bool success) callBack;
  const NotLoggedInScreen({super.key, required this.callBack});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: FooterView(
        child: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [

            Image.asset(
              Images.guest,
              width: MediaQuery.sizeOf(context).height*0.25,
              height: MediaQuery.sizeOf(context).height*0.25,
              cacheHeight: ImageCacheHelper.pixels(context, MediaQuery.sizeOf(context).height*0.25),
              cacheWidth: ImageCacheHelper.pixels(context, MediaQuery.sizeOf(context).height*0.25),
            ),
            SizedBox(height: MediaQuery.sizeOf(context).height*0.01),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
              child: Text(
                'you_are_not_logged_in'.tr,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: ProfileTokens.of(context).text),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: MediaQuery.sizeOf(context).height*0.01),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
              child: Text(
                'please_login_to_continue'.tr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7)),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: MediaQuery.sizeOf(context).height*0.04),

            SizedBox(
              width: 220,
              child: CustomButton(buttonText: 'login'.tr, height: 48, radius: Dimensions.radiusExtraLarge * 2, onPressed: () async {

                if(!ResponsiveHelper.isDesktop(context)) {
                  await Get.toNamed(RouteHelper.getSignInRoute(Get.currentRoute));
                }else{
                  Get.dialog(const Center(child: AuthDialogWidget(exitFromApp: false, backFromThis: true)),barrierDismissible: false).then((value) => callBack(true));
                }
                if(Get.find<OrderController>().showBottomSheet) {
                  Get.find<OrderController>().showRunningOrders();
                }
                callBack(true);

              }),
            ),

          ]),
        ),
      ),
    );
  }
}

// SUMMARY
// Signed-out placeholder shown on pages that need an account: an illustration, a short message and a
// rounded Login button that opens the sign-in flow and then calls back so the page can reload.
