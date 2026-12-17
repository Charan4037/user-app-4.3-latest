import 'package:expandable_bottom_sheet/expandable_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/features/refer_and_earn/widgets/bottom_sheet_view_widget.dart';
import 'package:sixam_mart/features/refer_and_earn/widgets/bottomsheet_for_mobile.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/footer_view.dart';
import 'package:sixam_mart/common/widgets/menu_drawer.dart';
import 'package:sixam_mart/common/widgets/not_logged_in_screen.dart';
import 'package:sixam_mart/common/widgets/profile_icon_tile_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/common/widgets/web_page_title_widget.dart';

class ReferAndEarnScreen extends StatefulWidget {
  final String? deeplinkUrlCode;
  const ReferAndEarnScreen({super.key, this.deeplinkUrlCode});

  @override
  State<ReferAndEarnScreen> createState() => _ReferAndEarnScreenState();
}

class _ReferAndEarnScreenState extends State<ReferAndEarnScreen> {

  GlobalKey<ExpandableBottomSheetState> key = GlobalKey();

  @override
  void initState() {
    super.initState();

    _initCall();
    if(widget.deeplinkUrlCode != null && widget.deeplinkUrlCode != 'null' && widget.deeplinkUrlCode!.isNotEmpty) {
      if(!AuthHelper.isLoggedIn()) {
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.offNamed(RouteHelper.getSignUpRoute(deeplinkCode: widget.deeplinkUrlCode));
        });
      }
    }
  }

  void _initCall(){
    if(AuthHelper.isLoggedIn() && Get.find<ProfileController>().userInfoModel == null) {
      Get.find<ProfileController>().getUserInfo();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = AuthHelper.isLoggedIn();
    final ProfileTokens t = ProfileTokens.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        debugPrint('===did pop: $didPop, result: $result');
        if(Get.find<SplashController>().deeplinkRoute != null) {
          Get.find<SplashController>().setDeeplink(null);
          Get.offAllNamed(RouteHelper.getInitialRoute());
        } else {
          Get.back();
        }
      },
      child: Scaffold(
          backgroundColor: t.page,
          endDrawer: const MenuDrawer(),endDrawerEnableOpenDragGesture: false,
          appBar: CustomAppBar(
            title: 'refer_and_earn'.tr,
            backgroundColor: t.card,
            onBackPressed: () {
              if(Get.find<SplashController>().deeplinkRoute != null) {
                Get.find<SplashController>().setDeeplink(null);
                Get.offAllNamed(RouteHelper.getInitialRoute());
              } else {
                Navigator.pop(context);
              }
            },
            menuWidget: Padding(
              padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
              child: CustomInkWell(
                onTap: () {
                  Get.bottomSheet(const BottomSheetForMobile());
                },
                child: Image.asset(Images.commentInfo, height: 25, color: t.brand),
              ),
            ),
          ),
          body: ExpandableBottomSheet(
            background: isLoggedIn ? SingleChildScrollView(
              padding: EdgeInsets.only(
                left: ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.paddingSizeLarge,
                right: ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.paddingSizeLarge,
                bottom: MediaQuery.paddingOf(context).bottom + Dimensions.paddingSizeLarge,
              ),
              child: Column(
                children: [
                  WebScreenTitleWidget(title: 'refer_and_earn'.tr ),
                  FooterView(
                    child: Center(
                      child: SizedBox(
                        width: Dimensions.webMaxWidth,
                        child: GetBuilder<ProfileController>(builder: (profileController) {
                          return Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                            const SizedBox(height: Dimensions.paddingSizeLarge),

                            Image.asset(
                              Images.referImage, width: 500,
                              height: ResponsiveHelper.isDesktop(context) ? 250 : 180, fit: BoxFit.contain,
                            ),
                            const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                            Container(
                              constraints: const BoxConstraints(maxWidth: 600),
                              decoration: t.cardDecoration(),
                              padding: EdgeInsets.all(ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeExtraLarge : Dimensions.paddingSizeLarge),
                              margin: EdgeInsets.symmetric(horizontal: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : 0),
                              child: Column(children: [
                                ResponsiveHelper.isDesktop(context) ? const SizedBox() : Text('earn_more_by_referring_friends'.tr, style: robotoRegular.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeSmall)),
                                ResponsiveHelper.isDesktop(context) ? const SizedBox() : const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                                ResponsiveHelper.isDesktop(context) ? const SizedBox() : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Text(
                                    '${'one_referral'.tr}= ', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                                  ),
                                  Text(
                                    PriceConverter.convertPrice(Get.find<SplashController>().configModel != null
                                        ? Get.find<SplashController>().configModel!.refEarningExchangeRate!.toDouble() : 0.0),
                                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault), textDirection: TextDirection.ltr,
                                  ),
                                ]),
                                ResponsiveHelper.isDesktop(context) ? const SizedBox() : const SizedBox(height: 40),

                                Text('invite_friends_and_business'.tr , style: robotoBold.copyWith(fontSize: Dimensions.fontSizeOverLarge, color: t.text), textAlign: TextAlign.center),
                                const SizedBox(height: Dimensions.paddingSizeSmall),

                                ResponsiveHelper.isDesktop(context) ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Text(
                                    '${'one_referral'.tr}= ', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                                  ),
                                  Text(
                                    PriceConverter.convertPrice(Get.find<SplashController>().configModel != null
                                        ? Get.find<SplashController>().configModel!.refEarningExchangeRate!.toDouble() : 0.0),
                                    style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall), textDirection: TextDirection.ltr,
                                  ),
                                ]) : const SizedBox(),
                                ResponsiveHelper.isDesktop(context) ?  const SizedBox(height: 40) : const SizedBox(),

                                ResponsiveHelper.isDesktop(context) ? const SizedBox() : Text('copy_your_code_share_it_with_your_friends'.tr , style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textSecondary), textAlign: TextAlign.center),
                                ResponsiveHelper.isDesktop(context) ? const SizedBox() : const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                                ResponsiveHelper.isDesktop(context) ? Align(
                                  alignment: Alignment.topLeft,
                                  child: Text('your_personal_code'.tr , style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall), textAlign: TextAlign.center),
                                ) : const SizedBox(),
                                ResponsiveHelper.isDesktop(context) ? const SizedBox() : Text('your_personal_code'.tr , style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted), textAlign: TextAlign.center),
                                const SizedBox(height: Dimensions.paddingSizeSmall),

                                DottedBorder(
                                  options: RoundedRectDottedBorderOptions(
                                    color: t.brand,
                                    strokeWidth: 1,
                                    strokeCap: StrokeCap.butt,
                                    dashPattern: const [8, 5],
                                    padding: const EdgeInsets.all(0),
                                    radius: Radius.circular( ResponsiveHelper.isDesktop(context) ? Dimensions.radiusDefault : 50),
                                  ),
                                  child: SizedBox(
                                    height: 50,
                                    child: (profileController.userInfoModel != null) ? Row(children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(left: Dimensions.paddingSizeLarge, right: Dimensions.paddingSizeLarge),
                                          child: Text(
                                            profileController.userInfoModel != null ? profileController.userInfoModel!.refCode ?? '' : '',
                                            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text),
                                            maxLines: 1, overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          if(profileController.userInfoModel!.refCode!.isNotEmpty){
                                            Clipboard.setData(ClipboardData(text: '${profileController.userInfoModel != null ? profileController.userInfoModel!.refCode : ''}'));
                                            showCustomSnackBar('referral_code_copied'.tr, isError: false);
                                          }
                                        },
                                        child: Container(
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular( ResponsiveHelper.isDesktop(context) ? Dimensions.radiusDefault : 50)),
                                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraLarge),
                                          margin: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                          child: Text('copy'.tr, style: robotoMedium.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeDefault)),
                                        ),
                                      ),
                                    ]) : const CircularProgressIndicator(),
                                  ),
                                ),
                                const SizedBox(height: Dimensions.paddingSizeLarge),

                                Text('or_share'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall), textAlign: TextAlign.center),
                                const SizedBox(height: Dimensions.paddingSizeLarge),

                                Wrap(children: [

                                  InkWell(
                                    onTap: () {
                                      SharePlus.instance.share(
                                        ShareParams(
                                          text: Get.find<SplashController>().configModel?.appUrlAndroid != null ? '${AppConstants.appName} ${'referral_code'.tr}: ${profileController.userInfoModel!.refCode} \n${'download_app_from_this_link'.tr}: ${Get.find<SplashController>().configModel?.appUrlAndroid}'
                                              : '${profileController.userInfoModel != null ? profileController.userInfoModel!.refCode : ''}',
                                        ),
                                      );
                                    },
                                    child: const ProfileIconTile(icon: Icons.share_outlined, size: 48),
                                  )
                                ]),
                              ]),
                            ),

                            ResponsiveHelper.isDesktop(context) ? const Padding(
                              padding: EdgeInsets.only(top: Dimensions.paddingSizeExtraLarge),
                              child: BottomSheetViewWidget(),
                            ) : const SizedBox(),

                          ]);
                        }
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ) : NotLoggedInScreen(callBack: (value){
              _initCall();
              setState(() {});
            }),
            key: key,
            expandableContent: const SizedBox(),
          ),
        ),
    );
  }
}

// SUMMARY
// Refer and earn page. Shows the customer's referral code with copy and share buttons and how much one referral
// earns, with an info sheet in the app bar and the signed-out state.
