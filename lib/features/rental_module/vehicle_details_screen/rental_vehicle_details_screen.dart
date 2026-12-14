import 'dart:io';

import 'package:sixam_mart/helper/image_cache_helper.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/quantity_button.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/taxi_add_favourite_view.dart';
import 'package:sixam_mart/features/rental_module/home/controllers/taxi_home_controller.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/controllers/taxi_cart_controller.dart';
import 'package:sixam_mart/features/rental_module/helper/rental_cart_builder.dart';
import 'package:sixam_mart/features/rental_module/helper/taxi_price_helper.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart_model.dart' show Carts;
import 'package:sixam_mart/features/rental_module/rental_checkout_screen/rental_checkout_screen.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/vendor/controllers/taxi_vendor_controller.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_provider_review_model.dart' hide Provider;
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/screens/provider_detail_screen.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/rental_set_location_screen.dart';
import 'package:sixam_mart/features/rental_module/widgets/rental_date_time_picker_sheet.dart';
import 'package:sixam_mart/features/rental_module/widgets/trip_duration_stepper.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/distance_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/string_extension.dart';
import 'package:sixam_mart/common/widgets/confirmation_bottom_sheet.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

part 'widgets/bottom_cart_section.dart';
part 'widgets/header_section.dart';
part 'widgets/provider_info_section.dart';
part 'widgets/rental_rules_section.dart';
part 'widgets/review_rating_section.dart';
part 'widgets/trip_info_sheet.dart';
part 'widgets/trip_setup_summary.dart';
part 'widgets/trip_total_view.dart';
part 'widgets/trip_type_section.dart';
part 'widgets/vehicle_features_section.dart';
part 'widgets/vehicle_info_section.dart';

class RentalVehicleDetailsScreen extends StatefulWidget {
  final int? vehicleId;
  final VehicleModel? vehicleModel;
  final bool? fromSelectVehicleScreen;
  final bool openTripInfo;
  final int initialQuantity;
  const RentalVehicleDetailsScreen({super.key,
    required this.vehicleId, this.vehicleModel, this.fromSelectVehicleScreen = false, this.openTripInfo = false,
    this.initialQuantity = 1,
  });

  @override
  State<RentalVehicleDetailsScreen> createState() => _RentalVehicleDetailsScreenState();
}

class _RentalVehicleDetailsScreenState extends State<RentalVehicleDetailsScreen> {

  int isExistInCartPosition = -1;
  bool _tripTypeChosen = false;
  // The bottom bar is rebuilt when another vehicle's details load in between, so the sheet's one opening is held here.
  late bool _tripInfoPending = widget.openTripInfo;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _appBarProgress = ValueNotifier<double>(0);
  final ValueNotifier<int> _selectedTabIndex = ValueNotifier<int>(0);
  final ValueNotifier<int> _tripTypePulse = ValueNotifier<int>(0);
  bool _reloading = false;
  bool _scrollingToTab = false;

  final GlobalKey _overviewKey = GlobalKey();
  final GlobalKey _tripTypeKey = GlobalKey();
  final GlobalKey _featuresKey = GlobalKey();
  final GlobalKey _rulesKey = GlobalKey();
  final GlobalKey _providerKey = GlobalKey();

  // Same order as the sections are laid out, so the scrolled-to section and the lit tab agree.
  List<GlobalKey> get _sectionKeys => [_overviewKey, _tripTypeKey, _featuresKey, _rulesKey, _providerKey];

  double get _appBarBottomY => MediaQuery.paddingOf(context).top + 110;

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _appBarProgress.dispose();
    _selectedTabIndex.dispose();
    _tripTypePulse.dispose();
    super.dispose();
  }

  void _pulseTripType() {
    _scrollToKey(_tripTypeKey);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _tripTypePulse.value = _tripTypePulse.value + 1;
    });
  }

  // Driven by the scroll itself rather than a threshold, so the bar and the pinned controls move
  // together with the finger instead of snapping once they cross a line.
  void _onScroll() {
    final double progress = ((_scrollController.offset - _appBarFadeStart) / (_appBarFadeEnd - _appBarFadeStart)).clamp(0.0, 1.0);
    if(progress != _appBarProgress.value) {
      _appBarProgress.value = progress;
    }
    _updateActiveTab();
  }

  static const double _appBarFadeStart = 190;
  static const double _appBarFadeEnd = 260;

  void _updateActiveTab() {
    if(!mounted || _scrollingToTab) return;
    // A section takes the tab once its title reaches the middle of the screen, not the top.
    final double threshold = MediaQuery.sizeOf(context).height / 2;
    int activeIndex = 0;
    double bestDy = -double.infinity;
    final List<GlobalKey> keys = _sectionKeys;
    for(int i = 0; i < keys.length; i++) {
      final BuildContext? ctx = keys[i].currentContext;
      if(ctx == null) continue;
      final RenderObject? ro = ctx.findRenderObject();
      if(ro is! RenderBox) continue;
      final double dy = ro.localToGlobal(Offset.zero).dy;
      if(dy <= threshold && dy > bestDy) {
        bestDy = dy;
        activeIndex = i;
      }
    }
    if(activeIndex != _selectedTabIndex.value) {
      _selectedTabIndex.value = activeIndex;
    }
  }

  void _loadData() {
    Get.find<TaxiHomeController>().getVehicleDetails(widget.vehicleId!).then((_) {
      if(!mounted) return;
      final VehicleModel? vehicle = Get.find<TaxiHomeController>().vehicleDetailsModel;
      if(vehicle?.providerId != null) {
        final TaxiVendorController vendorController = Get.find<TaxiVendorController>();
        vendorController.getTaxiProviderReviewDetails(vehicle!.providerId!);
        vendorController.getTaxiVendorDetails(vehicle.providerId!);
      }
    });
  }

  void _scrollToKey(GlobalKey key) {
    if(key == _overviewKey) {
      _animateToTab(key, 0.0);
      return;
    }
    final BuildContext? ctx = key.currentContext;
    if(ctx == null) return;
    final RenderObject? ro = ctx.findRenderObject();
    if(ro is! RenderBox) return;
    final double position = ro.localToGlobal(Offset.zero).dy;
    final double maxExtent = _scrollController.position.maxScrollExtent;
    final double target = (_scrollController.offset + position - _appBarBottomY).clamp(0.0, maxExtent);
    _animateToTab(key, target);
  }

  // The tapped tab stays lit through the scroll, since a short section can land with the next title past the middle.
  void _animateToTab(GlobalKey key, double target) {
    _selectedTabIndex.value = _sectionKeys.indexOf(key);
    _scrollingToTab = true;
    _scrollController.animateTo(target, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut)
        .whenComplete(() => _scrollingToTab = false);
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if(widget.fromSelectVehicleScreen ?? false) {
      // The trip was set up before the search, so the details screen inherits that choice rather
      // than asking for it again.
      _tripTypeChosen = true;
      Get.find<TaxiLocationController>().syncTripDurationFields();
      Get.find<TaxiLocationController>().ensureTripRouteMetrics();
    } else {
      Get.find<TaxiLocationController>().initialSetup();
      // A new booking starts on the first driving option, not the one a previous vehicle was left on.
      Get.find<TaxiLocationController>().setSelfDrive(false, willUpdate: false);
    }
    _loadData();
    if(widget.vehicleId != null) {
      isExistInCartPosition = Get.find<TaxiCartController>().isExistInCart(widget.vehicleId!);
    }
  }

  @override
  Widget build(BuildContext context) {

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
      // Opaque, so the screen below does not show through while the page slides in; same tint as before.
      backgroundColor: Color.alphaBlend(Theme.of(context).disabledColor.withValues(alpha: 0.08), Theme.of(context).colorScheme.surface),
      body: GetBuilder<TaxiHomeController>(
        builder: (taxiHomeController) {
          final VehicleModel? details = taxiHomeController.vehicleDetailsModel;
          final VehicleModel? vehicle = (details != null && details.id == widget.vehicleId)
              ? details
              : (widget.vehicleModel != null && widget.vehicleModel!.id == widget.vehicleId ? widget.vehicleModel : null);
          final int totalVehicles = vehicle?.totalVehicles ?? 0;

          final bool isOurVehicle = vehicle != null && vehicle.id == widget.vehicleId;
          final bool isTopRoute = ModalRoute.of(context)?.isCurrent ?? false;
          if(details != null && details.id != widget.vehicleId && !_reloading && isTopRoute) {
            _reloading = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if(mounted) _loadData();
            });
          } else if(isOurVehicle && _reloading) {
            _reloading = false;
          }

          final List<_AppBarTab> tabs = vehicle == null ? const <_AppBarTab>[] : <_AppBarTab>[
            _AppBarTab(label: 'overview'.tr, onTap: () => _scrollToKey(_overviewKey)),
            _AppBarTab(label: 'trip_type'.tr, onTap: () => _scrollToKey(_tripTypeKey)),
            _AppBarTab(label: 'vehicle_features'.tr, onTap: () => _scrollToKey(_featuresKey)),
            _AppBarTab(label: 'rental_rules_and_policies'.tr, onTap: () => _scrollToKey(_rulesKey)),
            _AppBarTab(label: 'provider_info'.tr, onTap: () => _scrollToKey(_providerKey)),
          ];

          return isOurVehicle ? Stack(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: CustomScrollView(controller: _scrollController, slivers: [

                  SliverToBoxAdapter(child: _HeaderSection(vehicle: vehicle)),

                  SliverToBoxAdapter(child: Container(key: _overviewKey, child: _VehicleInfoSection(vehicle: vehicle, totalVehicles: totalVehicles))),

                  // Arriving from a search, the trip is already set up: it is shown and changed,
                  // not picked from scratch.
                  SliverToBoxAdapter(child: Container(key: _tripTypeKey, child: (widget.fromSelectVehicleScreen ?? false)
                    ? _TripSetupSummary(vehicle: vehicle)
                    : _TripTypeSection(
                    vehicle: vehicle,
                    tripTypeChosen: _tripTypeChosen,
                    onTripTypeChosen: (bool chosen) {
                      if(chosen != _tripTypeChosen) {
                        setState(() => _tripTypeChosen = chosen);
                      }
                    },
                    pulseListenable: _tripTypePulse,
                  ))),

                  SliverToBoxAdapter(child: Container(key: _featuresKey, child: _VehicleFeaturesSection(vehicle: vehicle))),

                  SliverToBoxAdapter(child: Container(key: _rulesKey, child: _RentalRulesSection(vehicle: vehicle))),

                  SliverToBoxAdapter(child: Container(key: _providerKey, child: _ProviderInfoSection(vehicle: vehicle))),

                  const SliverToBoxAdapter(child: SizedBox(height: Dimensions.paddingSizeExtraLarge)),
                ]),
              ),

              _BottomCartSection(
                vehicle: vehicle, totalVehicles: totalVehicles, tripSetUp: widget.fromSelectVehicleScreen ?? false,
                tripTypeChosen: _tripTypeChosen, onRequestTripType: _pulseTripType,
                openTripInfo: _tripInfoPending, onTripInfoOpened: () => _tripInfoPending = false,
                initialQuantity: widget.initialQuantity,
              ),
            ]),

            Positioned(top: 0, left: 0, right: 0, child: ValueListenableBuilder<double>(
              valueListenable: _appBarProgress,
              builder: (_, double progress, _) => IgnorePointer(
                ignoring: progress < 1,
                child: Opacity(
                  opacity: progress,
                  child: ValueListenableBuilder<int>(
                    valueListenable: _selectedTabIndex,
                    builder: (_, int selectedIndex, _) => _DetailsAppBar(vehicle: vehicle, tabs: tabs, selectedIndex: selectedIndex),
                  ),
                ),
              ),
            )),

            // Above the bar, so the one set of controls is what the customer sees in both states.
            Positioned(top: 0, left: 0, right: 0, child: ValueListenableBuilder<double>(
              valueListenable: _appBarProgress,
              builder: (_, double progress, _) => _PinnedHeaderActions(
                vehicle: vehicle, isExistInCartPosition: isExistInCartPosition, progress: progress,
              ),
            )),
          ]) : const _VehicleDetailsShimmer();
        }
      ),
    ));
  }
}

class _VehicleDetailsShimmer extends StatelessWidget {
  const _VehicleDetailsShimmer();

  @override
  Widget build(BuildContext context) {
    final Color bar = Theme.of(context).disabledColor.withValues(alpha: 0.15);

    return Shimmer(
      duration: const Duration(seconds: 2),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(height: 325, width: double.infinity, color: bar),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(height: 22, width: 220, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusSmall))),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Container(height: 14, width: 140, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusSmall))),
              const SizedBox(height: Dimensions.paddingSizeDefault),

              Row(children: [
                Expanded(child: Container(height: 36, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)))),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(child: Container(height: 36, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)))),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(child: Container(height: 36, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)))),
              ]),
              const SizedBox(height: Dimensions.paddingSizeLarge),

              Container(height: 120, width: double.infinity, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusDefault))),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Container(height: 100, width: double.infinity, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusDefault))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _SmallCircleIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _SmallCircleIcon({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final Widget circle = Container(
      height: 24, width: 24,
      decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.08), shape: BoxShape.circle),
      child: Icon(icon, size: 16),
    );
    return onTap != null
        ? InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: circle)
        : circle;
  }
}

// SUMMARY
// Rental vehicle details page: header, overview, trip type or the trip already set up, features, rules and
// provider, with the bottom bar that books it; a rebooked trip opens its trip info sheet on arrival.
