import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/title_widget.dart';
import 'package:sixam_mart/features/address/controllers/address_controller.dart';
import 'package:sixam_mart/features/category/domain/models/category_model.dart';
import 'package:sixam_mart/features/dashboard/widgets/sliver_gap.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/features/pro/controllers/pro_controller.dart';
import 'package:sixam_mart/features/pro/screens/subscription_plan_screen.dart';
import 'package:sixam_mart/features/pro/widgets/pro_plan_banner_widget.dart';
import 'package:sixam_mart/features/reels/controllers/reels_controller.dart';
import 'package:sixam_mart/features/reels/widgets/reels_section_widget.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/vehicle_card_widget.dart';
import 'package:sixam_mart/features/rental_module/home/controllers/taxi_home_controller.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_category_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/home/screens/rental_category_vehicle_screen.dart';
import 'package:sixam_mart/features/rental_module/home/widgets/banner_widget.dart';
import 'package:sixam_mart/features/rental_module/home/widgets/my_address_widget.dart';
import 'package:sixam_mart/features/rental_module/home/widgets/rental_search_vehicle_card.dart';
import 'package:sixam_mart/features/rental_module/home/widgets/vehicle_category_list_widget.dart';
import 'package:sixam_mart/features/rental_module/home/widgets/rental_last_trips_section_widget.dart';
import 'package:sixam_mart/features/rental_module/home/widgets/verified_providers_section_widget.dart';
import 'package:sixam_mart/features/rental_module/rental_favourite/controllers/taxi_favourite_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/features/rental_module/vendor/controllers/verified_provider_controller.dart';
import 'package:sixam_mart/features/rental_module/widgets/coupons_widget.dart';
import 'package:sixam_mart/features/rental_module/widgets/refer_and_earn_new.dart';
import 'package:sixam_mart/features/rental_module/widgets/taxi_shimmer_view.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sliver_tools/sliver_tools.dart';

class RentalModuleScreen extends StatefulWidget {
  // Nothing is pinned here any more, but MainScreen reads this to offset its own overlay.
  static const double pinnedHeaderHeight = 0;

  final Key searchHeaderKey;
  final Key exploreRestaurantKey;
  const RentalModuleScreen({super.key, required this.searchHeaderKey, required this.exploreRestaurantKey});

  @override
  State<RentalModuleScreen> createState() => _RentalModuleScreenState();
}

class _RentalModuleScreenState extends State<RentalModuleScreen> {

  @override
  void initState() {
    super.initState();

    Get.find<TaxiHomeController>().getTaxiBannerList(false);
    Get.find<TaxiHomeController>().getTopRatedCarList(1, false);
    Get.find<TaxiHomeController>().getVehicleCategoryList();
    Get.find<ReelsController>().getReelsList(offset: 1);
    Get.find<VerifiedProviderController>().getVerifiedProviders(1, notify: false);
    if(_repeatOrderEnabled) {
      Get.find<VerifiedProviderController>().getLastTrips();
    }

    if (AuthHelper.isLoggedIn()) {
      Get.find<AddressController>().getAddressList();
      if(_repeatOrderEnabled) {
        Get.find<OrderController>().getLastOrders(reload: false, isHome: false);
      }
      Get.find<TaxiOrderController>().getTripList(1, isRunning: false, fromHome: true);
      Get.find<TaxiHomeController>().getTaxiCouponList(false);
      Get.find<TaxiFavouriteController>().getFavouriteTaxiList();
    }

    Get.find<TaxiLocationController>().initialTripSetup();
    Get.find<TaxiLocationController>().getHistoryAddresses();
  }

  bool get _repeatOrderEnabled => Get.find<SplashController>().configModel?.repeatOrderOption == 1;

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = AuthHelper.isLoggedIn();

    return MultiSliver(children: [

      sliverGepY(value: Dimensions.paddingSizeExtraLarge),

      const SliverToBoxAdapter(child: RentalSearchVehicleCard()),

      // Each section below is paired with the gap that precedes it, so a section that
      // has nothing to show takes no vertical space either. Previously the gap was an
      // unconditional `sliverGepY` while only the section collapsed, which left a band
      // of empty space wherever a section was hidden.


      // browse by category
      _SectionSliver<TaxiHomeController>(
        gap: Dimensions.paddingSizeExtremeLarge,
        visible: _hasVehicleCategories,
        child: GetBuilder<TaxiHomeController>(builder: (taxiHomeController) {
          // Still loading. `_hasVehicleCategories` has already reserved the slot,
          // so returning nothing here left a blank band where the strip will be —
          // the shared category shimmer fills it with the real cell geometry.
          if (taxiHomeController.vehicleCategoryModel == null) {
            return Column(children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                child: TitleWidget(title: 'browse_by_categories'.tr),
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              const VehicleCategoryShimmer(),
            ]);
          }
          final List<CategoryModel> categories = taxiHomeController.vehicleCategoryModel?.vehicles?.map((vehicle) {
            return CategoryModel(
              id: vehicle.id,
              name: vehicle.name,
              imageFullUrl: vehicle.imageFullUrl,
            );
          }).toList() ?? [];
          return categories.isNotEmpty ? Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault), 
              child: TitleWidget(title: 'browse_by_categories'.tr),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            VehicleCategoryListWidget(
              categories: categories,
              onCategoryTap: (category) => Get.to(() => RentalCategoryVehicleScreen(categoryId: category.id)),
            ),
          ]) : const SizedBox();
        }),
      ),

      const _SectionSliver<TaxiHomeController>(
        gap: 0,
        visible: BannerWidget.hasContent,
        child: BannerWidget(),
      ),

      // pro plan banner — only for a pro-enabled install
      if(Get.find<SplashController>().proMemberStatus) ...[
        sliverGepY(value: Dimensions.paddingSizeLarge),
        const SliverToBoxAdapter(child: _RentalProPlanBanner()),
      ],

      // Section: last trips — repeating a trip is all it offers, so it goes with it.
      if(_repeatOrderEnabled) const _SectionSliver<VerifiedProviderController>(
        gap: Dimensions.paddingSizeLarge,
        visible: RentalLastTripsSectionWidget.hasContent,
        child: RentalLastTripsSectionWidget(),
      ),

      // Add Address
      if(isLoggedIn && MyAddressWidget.hasContent()) ...[
        sliverGepY(value: Dimensions.paddingSizeDefault),
        const SliverToBoxAdapter(child: MyAddressWidget()),
      ],

      const _SectionSliver<ReelsController>(
        gap: Dimensions.paddingSizeDefault,
        visible: _hasReels,
        child: ReelsSectionWidget(),
      ),

      // Top rated vehicles
      _SectionSliver<TaxiHomeController>(
        gap: Dimensions.paddingSizeDefault,
        visible: _hasTopRatedVehicles,
        child: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeLarge),
          child: GetBuilder<TaxiHomeController>(builder: (taxiHomeController) {
            return taxiHomeController.topRatedCarsModel != null && taxiHomeController.topRatedCarsModel!.vehicles != null
              ? taxiHomeController.topRatedCarsModel!.vehicles!.where((vehicle) => vehicle.status == 1).isNotEmpty
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('discover_local_favorites'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                      Text(
                        'most_trusted_vehicles_chosen_by_thousands_of_users'.tr,
                        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
                      ),
                    ]),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  // Shared with the loading state so the rail cannot change height
                  // when the vehicles arrive.
                  SizedBox(height: TopRatedVehicleShimmerView.railHeight, child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: taxiHomeController.topRatedCarsModel!.vehicles!.length,
                    padding: const EdgeInsets.only(left: 16),
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      if(taxiHomeController.topRatedCarsModel!.vehicles![index].status != 1) {
                        return const SizedBox();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
                        child: VehicleCardWidget(vehicleModel: taxiHomeController.topRatedCarsModel!.vehicles![index]),
                      );
                    },
                  )),
                ]) : const SizedBox() : const TopRatedVehicleShimmerView();}),
        ),
      ),

      const _SectionSliver<VerifiedProviderController>(
        gap: Dimensions.paddingSizeLarge,
        visible: VerifiedProvidersSectionWidget.hasContent,
        child: VerifiedProvidersSectionWidget(),
      ),

      if(isLoggedIn) const _SectionSliver<TaxiHomeController>(
        gap: Dimensions.paddingSizeSmall,
        visible: CouponWidget.hasContent,
        child: CouponWidget(),
      ),

      sliverGepY(value: Dimensions.paddingSizeSmall),
      const SliverToBoxAdapter(child: ReferAndEarnCard()),

    ]);
  }

  /// Mirrors the browse-by-category section's own condition.
  static bool _hasVehicleCategories(TaxiHomeController controller) {
    return controller.vehicleCategoryModel == null
        || (controller.vehicleCategoryModel!.vehicles ?? const <Vehicles>[]).isNotEmpty;
  }

  /// Mirrors the top-rated section's own condition, including the `status == 1` filter
  /// it applies before deciding whether to draw.
  static bool _hasTopRatedVehicles(TaxiHomeController controller) {
    final List<VehicleModel>? vehicles = controller.topRatedCarsModel?.vehicles;
    if (vehicles == null) {
      return true; // still loading — the shimmer needs the slot
    }
    return vehicles.any((VehicleModel vehicle) => vehicle.status == 1);
  }

  /// Mirrors ReelsSectionWidget's own condition; it is shared, so it cannot carry this.
  static bool _hasReels(ReelsController controller) {
    if (controller.reelsList == null) {
      return controller.isLoading; // shimmer only while the first load is in flight
    }
    return controller.reelsList!.isNotEmpty;
  }
}

/// A section paired with the gap that precedes it.
///
/// Renders `gap + child` when [visible] says the section will draw, and nothing at all
/// otherwise, so a hidden section leaves no empty band behind. The predicate runs inside
/// this sliver's own [GetBuilder], so only this section rebuilds when its data arrives.
class _SectionSliver<T extends GetxController> extends StatelessWidget {
  final double gap;
  final bool Function(T controller) visible;
  final Widget child;

  const _SectionSliver({required this.gap, required this.visible, required this.child});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: GetBuilder<T>(builder: (T controller) {
        if (!visible(controller)) {
          return const SizedBox.shrink();
        }
        return Column(children: [
          if (gap > 0) SizedBox(height: gap),
          child,
        ]);
      }),
    );
  }
}

class _RentalProPlanBanner extends StatelessWidget {
  const _RentalProPlanBanner();

  @override
  Widget build(BuildContext context) {
    if (!Get.find<SplashController>().proMemberStatus) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      child: ProPlanBannerWidget(
        onSubscribe: () {
          // Rental home lives on the dashboard's home tab (active module = rental), so save that
          // route to redirect back here after subscribing instead of relying on Get.currentRoute.
          Get.find<ProController>().saveCurrentPath(route: RouteHelper.getMainRoute('home'));
          SubscriptionPlanScreen.open();
        },
      ),
    );
  }
}

// SUMMARY
// Rental module home. Stacks the search-vehicle card, banners,
// vehicle categories, the pro banner, last trips, saved addresses, reels, top rated
// vehicles, verified providers, coupons and refer-and-earn — each section collapsing
// with its own gap when it has nothing to show or its feature is switched off.
