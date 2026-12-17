import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/auth/screens/sign_in_screen.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class LoginWarningDialog extends StatelessWidget {
  const LoginWarningDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return DialogFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const DialogBadge(icon: Icons.lock_outline),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Text('login_or_signup'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text)),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Text(
          'to_explore_this_feature_please_login_to_your_account'.tr,
          textAlign: TextAlign.center,
          style: robotoRegular.copyWith(color: t.textSecondary),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        DialogButtons(
          primaryText: 'login'.tr,
          onPrimary: () async {
            await Get.to(() => const SignInScreen(exitFromApp: false, backFromThis: true, fromRideDialog: true));
            if(AuthHelper.isLoggedIn()) {
              Get.back(result: true);
              Get.find<ProfileController>().getUserInfo();
            } else {
              Get.back(result: false);
            }
          },
          secondaryText: 'cancel'.tr,
          onSecondary: () => Get.back(result: false),
        ),
      ]),
    );
  }
}

// SUMMARY
// Dialog asking a guest to log in before using a ride feature. Opens the sign-in screen and returns whether the user ended up logged in.
