import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:sixam_mart/common/widgets/paginated_list_view.dart';
import 'package:sixam_mart/features/pro/controllers/pro_controller.dart';
import 'package:sixam_mart/features/pro/screens/subscription_plan_screen.dart';
import 'package:sixam_mart/features/pro/widgets/pro_plan_banner_widget.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/rental_module/select_vehicle_screen/search_vehicle_screen.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/features/rental_module/vendor/controllers/taxi_vendor_controller.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/widgets/provider_overview_widget.dart';
import 'package:sixam_mart/features/rental_module/vendor/widgets/provider_sliver_header.dart';
import 'package:sixam_mart/features/rental_module/vendor/widgets/search_and_filter_widget.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/vehicle_card_widget.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

import '../widgets/vendor_vehicle_list_shimmer.dart';

class ProviderDetailScreen extends StatefulWidget {
  final int? vendorId;
  const ProviderDetailScreen({super.key, required this.vendorId});

  @override
  State<ProviderDetailScreen> createState() => _ProviderDetailScreenState();
}

class _ProviderDetailScreenState extends State<ProviderDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  String searchName = '';

  @override
  void initState() {
    super.initState();

    // Reset first: the controller outlives the screen, and the list request below reads these.
    Get.find<TaxiVendorController>().initFilterSetup(willUpdate: false, resetCeiling: true);
    Get.find<TaxiVendorController>().setCategoryId(null, canUpdate: false);
    Get.find<TaxiVendorController>().getTaxiVendorDetails(widget.vendorId!);
    Get.find<TaxiVendorController>().getVendorBannerList(widget.vendorId!);
    Get.find<TaxiVendorController>().getVendorVehicleList(offset: 1, vendorId: widget.vendorId!, searchName: '', canUpdate: false);
    Get.find<TaxiVendorController>().getVendorVehicleCategoryList();
    if(AuthHelper.isLoggedIn() && Get.find<SplashController>().proMemberStatus && Get.find<ProfileController>().proStatus){
      Get.find<ProController>().getProActiveOffer(moduleType: Get.find<SplashController>().module?.moduleType);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _searchVehicles(String? name) async {
    if (name == null) return;
    // Show the new search term and the shimmer straight away, rather than
    // leaving the old list on screen until the response arrives.
    setState(() => searchName = name);
    await Get.find<TaxiVendorController>().getVendorVehicleList(offset: 1, vendorId: widget.vendorId!, searchName: name);
  }

  void _openSearch() {
    if (Get.find<TaxiVendorController>().taxiVendorVehicleList == null) return;
    Get.to(() => const SearchVehicleScreen(), transition: Transition.fadeIn, duration: const Duration(milliseconds: 250))
        ?.then((value) => _searchVehicles(value));
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: GetBuilder <TaxiVendorController>(builder: (vendorController){
        TaxiVendorModel? vendor = vendorController.taxiVendor;

        if (vendor == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return CustomScrollView(slivers: [
          ProviderSliverHeader(vendor: vendor, banners: vendorController.vendorBannerList, onSearch: _openSearch),

          SliverToBoxAdapter(
            child: Container(
              color: Theme.of(context).cardColor,
              child: Column(children: [
                ProviderOverviewWidget(vendor: vendor, isOpen: vendorController.isProviderOpenNow(vendor.status == 1, vendor.schedules)),

                GetBuilder<ProfileController>(builder: (profileController) {
                  // Members see their benefit as a card in the overview row instead.
                  if (!Get.find<SplashController>().proMemberStatus || profileController.proStatus) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, 0, Dimensions.paddingSizeLarge, Dimensions.paddingSizeSmall),
                    child: ProPlanBannerWidget(
                      onSubscribe: () {
                        Get.find<ProController>().saveCurrentPath(route: RouteHelper.getVendorDetailRoute(widget.vendorId));
                        SubscriptionPlanScreen.open();
                      },
                    ),
                  );
                }),
              ]),
            ),
          ),

          SliverPersistentHeader(
            pinned: true,
            delegate: SliverDelegate(
              height: 100,
              child: SearchAndFilterWidget(
                taxiVendorController: vendorController,
                vendorId: widget.vendorId,
                searchName: searchName,
              ),
            ),
          ),

          if (searchName.isNotEmpty) SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 1))],
              ),
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

                RichText(text: TextSpan(children: <TextSpan>[

                  TextSpan(text: '${vendorController.taxiVendorVehicleList == null ? '…' : vendorController.taxiVendorVehicleList!.totalSize??0} ', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge!.color)),

                  TextSpan(text: 'result_found_for'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge!.color)),

                  TextSpan(text: ' $searchName', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge!.color))

                ])),

                InkWell(
                  onTap: () async {
                    setState(() {
                      searchName = '';
                    });
                    await vendorController.getVendorVehicleList(offset: 1, vendorId: widget.vendorId!, searchName: searchName);
                  },
                  child: Icon(Icons.close, size: Dimensions.fontSizeExtraLarge, color: Colors.grey),
                ),
              ]),
            ),
          ),

          SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: KeyedSubtree(
                key: ValueKey<bool>(vendorController.taxiVendorVehicleList == null),
                child: vendorController.taxiVendorVehicleList != null ? vendorController.taxiVendorVehicleList!.vehicles!.isNotEmpty ? PaginatedListView(
              scrollController: _scrollController,
              onPaginate: (int? offset) async => vendorController.getVendorVehicleList(offset: offset!, vendorId: widget.vendorId!),
              totalSize: vendorController.taxiVendorVehicleList?.totalSize,
              offset: vendorController.taxiVendorVehicleList?.offset,
              itemView:  ListView.builder(
                scrollDirection: Axis.vertical,
                itemCount: vendorController.taxiVendorVehicleList!.vehicles!.length,
                padding: const EdgeInsets.only(bottom: 50),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
                    child: VehicleCardWidget(vehicleModel: vendorController.taxiVendorVehicleList!.vehicles![index], providerLogo: vendor.logoFullUrl),
                  );
                },
              ),
            ) : NoDataScreen(text: 'no_vehicle_available'.tr) : const VendorVehicleListShimmer(),
              ),
            ),
          ),
        ]);
      }),
    );

  }
}

class SliverDelegate extends SliverPersistentHeaderDelegate {
  Widget child;
  double height;

  SliverDelegate({required this.child, this.height = 50});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(SliverDelegate oldDelegate) {
    return oldDelegate.maxExtent != height || oldDelegate.minExtent != height || child != oldDelegate.child;
  }
}

// SUMMARY
// Rental provider page. Shows a collapsing cover header with search and favourite, the provider overview,
// and offers, then a pinned filter bar over the provider's vehicle list with search-result handling.
