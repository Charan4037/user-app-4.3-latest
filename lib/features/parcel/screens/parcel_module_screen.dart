import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/location/controllers/location_controller.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/parcel/controllers/parcel_controller.dart';
import 'package:sixam_mart/features/parcel/widgets/parcel_hero_widget.dart';
import 'package:sixam_mart/features/dashboard/widgets/sliver_gap.dart';
import 'package:sixam_mart/features/parcel/screens/parcel_category_new_screen.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sliver_tools/sliver_tools.dart';

class ParcelModuleScreen extends StatefulWidget {
  // MainScreen reads this to keep the back-to-top button clear of the pinned bar.
  static const double pinnedHeaderHeight = 74.0;

  final Key searchHeaderKey;
  final Key exploreRestaurantKey;
  const ParcelModuleScreen({super.key, required this.searchHeaderKey, required this.exploreRestaurantKey});

  @override
  State<ParcelModuleScreen> createState() => _ParcelModuleScreenState();
}

class _ParcelModuleScreenState extends State<ParcelModuleScreen> {
  @override
  void initState() {
    super.initState();
    if(AuthHelper.isLoggedIn()) {
      Get.find<ParcelController>().loadParcelRecentAddresses();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiSliver(children: [

      const SliverToBoxAdapter(child: ParcelHeroWidget()),
      sliverGepY(value: Dimensions.paddingSizeSmall),

      const SliverPersistentHeader(
        pinned: true,
        delegate: _ParcelDeliverySearchBarDelegate(),
      ),

      const SliverToBoxAdapter(child: _ParcelRecentAddressChips()),

      // category
      const SliverToBoxAdapter(child: ParcelCategoryNewScreen()),
      sliverGepY(value: Dimensions.paddingSizeDefault),
    ]);
  }
}

class _ParcelDeliverySearchBarDelegate extends SliverPersistentHeaderDelegate {
  const _ParcelDeliverySearchBarDelegate();

  static const double _height = ParcelModuleScreen.pinnedHeaderHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: ProfileTokens.of(context).page,
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall + 2,
      ),
      child: const _ParcelDeliverySearchBar(),
    );
  }

  @override double get maxExtent => _height;
  @override double get minExtent => _height;
  @override bool shouldRebuild(_ParcelDeliverySearchBarDelegate old) => false;
}

void _openParcelLocationFlow() {
  if (AddressHelper.getUserAddressFromSharedPref() == null) {
    Get.find<LocationController>().navigateToLocationScreen('home', canRoute: true);
    return;
  }
  final ParcelController parcelController = Get.find<ParcelController>();
  if(parcelController.parcelCategoryList == null) {
    parcelController.getParcelCategoryList().then((_) {
      if(parcelController.parcelCategoryList != null) {
        Get.toNamed(RouteHelper.getParcelLocationRoute(parcelController.parcelCategoryList![0]));
      }
    });
    return;
  }
  Get.toNamed(RouteHelper.getParcelLocationRoute(parcelController.parcelCategoryList![0]));
}

class _ParcelDeliverySearchBar extends StatelessWidget {
  const _ParcelDeliverySearchBar();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens tokens = ProfileTokens.of(context);
    final Color brand = Theme.of(context).primaryColor;

    return GestureDetector(
      onTap: _openParcelLocationFlow,
      child: Container(
        height: 54,
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, 0, Dimensions.paddingSizeSmall, 0),
        decoration: tokens.cardDecoration().copyWith(
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge + Dimensions.radiusDefault),
          boxShadow: [BoxShadow(color: brand.withValues(alpha: tokens.dark ? 0.0 : 0.10), blurRadius: 14, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
          Container(
            height: 36, width: 36,
            decoration: BoxDecoration(color: brand.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(Icons.location_on_rounded, size: 20, color: brand),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Expanded(
            child: Text(
              'search_delivery_address'.tr,
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: tokens.textMuted),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Container(
            height: 36, width: 36,
            decoration: BoxDecoration(color: brand, shape: BoxShape.circle),
            child: const Icon(Icons.arrow_forward_rounded, size: 20, color: Colors.white),
          ),
        ]),
      ),
    );
  }
}

class _ParcelRecentAddressChips extends StatelessWidget {
  const _ParcelRecentAddressChips();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ParcelController>(builder: (parcelController) {
      final List<AddressModel> addresses = parcelController.parcelRecentAddresses;
      if(addresses.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
        child: SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            itemCount: addresses.length,
            separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeSmall),
            itemBuilder: (context, index) => _ParcelAddressChip(address: addresses[index]),
          ),
        ),
      );
    });
  }
}

class _ParcelAddressChip extends StatelessWidget {
  final AddressModel address;
  const _ParcelAddressChip({required this.address});

  IconData get _icon {
    switch(address.addressType?.toLowerCase()) {
      case 'home': return Icons.home_outlined;
      case 'office': return Icons.work_outline_rounded;
      default:      return Icons.location_on_outlined;
    }
  }

  String get _shortLabel {
    final String raw = (address.address ?? '').trim();
    if(raw.isEmpty) return '';
    return raw.split(',').first.trim();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens tokens = ProfileTokens.of(context);

    return InkWell(
      onTap: () {
        Get.find<ParcelController>().setPendingDestination(address);
        _openParcelLocationFlow();
      },
      borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault - 2),
        decoration: tokens.cardDecoration().copyWith(borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(_icon, size: 16, color: Theme.of(context).primaryColor),
          const SizedBox(width: 6),
          Text(
            _shortLabel,
            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: tokens.text),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ]),
      ),
    );
  }
}

// SUMMARY
// Parcel tab of the home screen: hero banner, a pinned "where to" pill that opens the send flow, recent-address chips and the parcel-type cards.
