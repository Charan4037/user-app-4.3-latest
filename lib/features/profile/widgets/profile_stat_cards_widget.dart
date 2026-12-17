import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/common/widgets/profile_icon_tile_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/order/screens/my_order_screen.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ProfileStatCardsWidget extends StatelessWidget {
  const ProfileStatCardsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(builder: (profileController) {
      final bool isLoggedIn = AuthHelper.isLoggedIn();
      if (!isLoggedIn || profileController.userInfoModel == null) {
        return const SizedBox.shrink();
      }

      final user = profileController.userInfoModel!;
      final config = Get.find<SplashController>().configModel!;
      final List<_StatItemData> items = [
        if (config.loyaltyPointStatus == 1) _StatItemData(
          icon: Icons.stars_rounded,
          value: (user.loyaltyPoint ?? 0).toString(),
          labelKey: 'loyalty_point',
          onTap: () => Get.toNamed(RouteHelper.getLoyaltyRoute()),
        ),
        if (config.customerWalletStatus == 1) _StatItemData(
          icon: Icons.account_balance_wallet_outlined,
          value: PriceConverter.convertPrice(user.walletBalance, forMenuWallet: true),
          labelKey: 'wallet',
          onTap: () => Get.toNamed(RouteHelper.getWalletRoute()),
        ),
        _StatItemData(
          icon: Icons.shopping_bag_outlined,
          value: (user.orderCount ?? 0).toString(),
          labelKey: 'order',
          onTap: () => Get.to(() => const MyOrderScreen()),
        ),
      ];

      return Padding(
        padding: const EdgeInsets.fromLTRB(
          Dimensions.paddingSizeDefault,
          Dimensions.paddingSizeLarge,
          Dimensions.paddingSizeDefault,
          0,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int index = 0; index < items.length; index++) ...[
                if (index > 0) const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(child: _StatCard(data: items[index])),
              ],
            ],
          ),
        ),
      );
    });
  }
}

class _StatItemData {
  final IconData icon;
  final String value;
  final String labelKey;
  final VoidCallback onTap;

  const _StatItemData({
    required this.icon,
    required this.value,
    required this.labelKey,
    required this.onTap,
  });
}

class _StatCard extends StatelessWidget {
  final _StatItemData data;
  const _StatCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Material(
      color: t.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        side: BorderSide(color: t.cardBorder),
      ),
      child: InkWell(
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeExtraSmall,
            vertical: Dimensions.paddingSizeDefault,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ProfileIconTile(icon: data.icon, size: 42),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  data.value,
                  maxLines: 1,
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.text),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data.labelKey.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// Row of profile stat tiles. Shows the customer's loyalty points, wallet balance and
// order count — each only while that feature is switched on — and opens the matching
// screen when one is tapped.
