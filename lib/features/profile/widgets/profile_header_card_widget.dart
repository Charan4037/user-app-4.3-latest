import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/header_top_bar_widget.dart';
import 'package:sixam_mart/features/auth/widgets/auth_dialog_widget.dart';
import 'package:sixam_mart/features/pro/widgets/pro_badge_avatar_widget.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class ProfileHeaderCardWidget extends StatelessWidget {
  final bool showTopBar;
  final VoidCallback? onBackPressed;
  const ProfileHeaderCardWidget({super.key, this.showTopBar = true, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(builder: (profileController) {
      final bool isLoggedIn = AuthHelper.isLoggedIn();
      final bool isLoading = isLoggedIn && profileController.userInfoModel == null;
      final String imageUrl = (isLoggedIn && profileController.userInfoModel != null)
          ? (profileController.userInfoModel!.imageFullUrl ?? '')
          : '';

      return Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          top: showTopBar ? MediaQuery.paddingOf(context).top : Dimensions.paddingSizeLarge,
          bottom: Dimensions.paddingSizeExtraLarge,
        ),
        decoration: BoxDecoration(
          color: ProfileTokens.of(context).headerColor,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(Dimensions.radiusExtraLarge * 1.5)),
        ),
        child: Column(
          children: [
            if (showTopBar) ...[
              HeaderTopBar(title: 'my_profile'.tr, onBackPressed: onBackPressed),
              const SizedBox(height: Dimensions.paddingSizeSmall),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
              child: Column(
                children: [
                  _Avatar(imageUrl: imageUrl, isLoggedIn: isLoggedIn),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  if (isLoading) ...[
                    const _ShimmerLine(width: 150),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    const _ShimmerLine(width: 100),
                  ] else ...[
                    Text(
                      isLoggedIn
                          ? '${profileController.userInfoModel?.fName ?? ''} ${profileController.userInfoModel?.lName ?? ''}'.trim()
                          : 'guest_user'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: Colors.white),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    if (isLoggedIn)
                      Text(
                        '${'joined'.tr}: ${profileController.userInfoModel?.createdAt != null ? DateConverter.containTAndZToUTCFormat(profileController.userInfoModel!.createdAt!) : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white.withValues(alpha: 0.85)),
                      )
                    else ...[
                      Text(
                        'for_more_personalised_and_smooth_experience'.tr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white.withValues(alpha: 0.85)),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _LoginButton(profileController: profileController),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _Avatar extends StatelessWidget {
  final String imageUrl;
  final bool isLoggedIn;
  const _Avatar({required this.imageUrl, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    final Widget avatar = Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: ClipOval(
        child: CustomImage(
          image: imageUrl,
          placeholder: Images.guestIcon,
          width: 82,
          height: 82,
          fit: BoxFit.cover,
          cacheWidth: ImageCacheHelper.pixels(context, 82),
        ),
      ),
    );

    return isLoggedIn ? ProBadgeAvatarWidget(badgeSize: 28, child: avatar) : avatar;
  }
}

class _LoginButton extends StatelessWidget {
  final ProfileController profileController;
  const _LoginButton({required this.profileController});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: InkWell(
        onTap: () async {
          if (!ResponsiveHelper.isDesktop(context)) {
            await Get.toNamed(RouteHelper.getSignInRoute(Get.currentRoute));
            if (AuthHelper.isLoggedIn()) {
              profileController.getUserInfo();
            }
          } else {
            Get.dialog(const Center(child: AuthDialogWidget(exitFromApp: true, backFromThis: true)));
          }
        },
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeExtraLarge,
            vertical: Dimensions.paddingSizeSmall + 2,
          ),
          child: Text(
            'login_signup'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: ProfileTokens.of(context).headerColor),
          ),
        ),
      ),
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  final double width;
  const _ShimmerLine({required this.width});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Container(
        height: 14,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        ),
      ),
    );
  }
}

// SUMMARY
// Green header at the top of the profile page, running from the status bar down. Holds the
// back button and page title, then the customer's avatar, name and join date, or for a guest a
// welcome line with a Log in / Sign up button, with shimmer while loading.
