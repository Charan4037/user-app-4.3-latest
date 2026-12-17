import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/footer_view.dart';
import 'package:sixam_mart/common/widgets/menu_drawer.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/support/widgets/support_button_widget.dart';
import 'package:sixam_mart/features/support/widgets/support_hero_card_widget.dart';
import 'package:sixam_mart/features/support/widgets/web_help_support_widget.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:url_launcher/url_launcher_string.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  Future<void> _callSupport() async {
    final String? phone = Get.find<SplashController>().configModel!.phone;
    if(await canLaunchUrlString('tel:$phone')) {
      launchUrlString('tel:$phone');
    }else {
      showCustomSnackBar('${'can_not_launch'.tr} $phone');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      backgroundColor: isDesktop ? null : t.page,
      appBar: CustomAppBar(title: 'help_support'.tr, backgroundColor: isDesktop ? null : t.card),
      endDrawer: const MenuDrawer(), endDrawerEnableOpenDragGesture: false,
      body: SingleChildScrollView(
        padding: isDesktop ? EdgeInsets.zero : const EdgeInsets.all(Dimensions.paddingSizeDefault),
        physics: const BouncingScrollPhysics(),
        child: Center(child: FooterView(
          child: isDesktop ? const SizedBox(
            width: double.infinity, height: 650,
            child: WebSupportScreen(),
          ) : ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Dimensions.webMaxWidth),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SupportHeroCard(onGetInTouch: _callSupport),
              const SizedBox(height: Dimensions.paddingSizeExtraLarge),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
                child: Text('contact_us'.tr.toUpperCase(), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, letterSpacing: 0.4, color: t.textSecondary)),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              SupportButtonWidget(
                icon: Icons.location_on_outlined, title: 'address'.tr, color: Theme.of(context).primaryColor,
                info: Get.find<SplashController>().configModel!.address,
                onTap: () {},
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              SupportButtonWidget(
                icon: Icons.call_outlined, title: 'call'.tr, color: Colors.red,
                info: Get.find<SplashController>().configModel!.phone,
                onTap: _callSupport,
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              SupportButtonWidget(
                icon: Icons.mail_outline, title: 'email_us'.tr, color: Colors.green,
                info: Get.find<SplashController>().configModel!.email,
                onTap: () {
                  final Uri emailLaunchUri = Uri(
                    scheme: 'mailto',
                    path: Get.find<SplashController>().configModel!.email,
                  );
                  launchUrlString(emailLaunchUri.toString());
                },
              ),
            ]),
          ),
        )),
      ),
    );
  }
}

// SUMMARY
// Help & Support page. Opens with a dark "we're here to help" card with a call button, then lists the store address,
// phone number (opens the dialer) and email (opens the mail app) as outlined cards; desktop shows the web layout.
