import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/vehicle_card_widget.dart';
import 'package:sixam_mart/features/rental_module/home/controllers/taxi_home_controller.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/selected_cars_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/rental_set_location_screen.dart';
import 'package:sixam_mart/features/rental_module/select_vehicle_screen/widgets/edit_search_summary_sheet.dart';
import 'package:sixam_mart/features/rental_module/select_vehicle_screen/widgets/vehicle_search_filter_sheet.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class VehicleSearchResultScreen extends StatefulWidget {
  const VehicleSearchResultScreen({super.key});

  @override
  State<VehicleSearchResultScreen> createState() => _VehicleSearchResultScreenState();
}

class _VehicleSearchResultScreenState extends State<VehicleSearchResultScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    Get.find<TaxiLocationController>().setAccountPickupAddress();
    // Each search starts with only its own setup to switch back to.
    Get.find<TaxiLocationController>().forgetFlowSetups();
    Get.find<TaxiHomeController>().initFilterSetup();
    Get.find<TaxiHomeController>().getSelectedCars(offset: 1, reload: false, fromTripSetup: true);
    _scrollController.addListener(_loadMore);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _editSearch() {
    Get.find<TaxiLocationController>().beginSetupEdit();
    _openEditSheet();
  }

  Future<void> _openEditSheet() async {
    final dynamic request = await Get.bottomSheet(
      const EditSearchSummarySheet(),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
    if(!mounted) {
      return;
    }

    if(request == EditSearchSummarySheet.updateSearch) {
      _reload();
      return;
    }

    if(request != EditSearchSummarySheet.editPickup && request != EditSearchSummarySheet.editDestination) {
      // Closed without updating, so the search stays the one the results were found for.
      Get.find<TaxiLocationController>().discardSetupEdit();
      return;
    }

    // The sheet closed to let the address screen open from the page, the way it opens from the
    // home card, and comes back once the address is set.
    final TaxiLocationController locationController = Get.find<TaxiLocationController>();
    await Get.to(() => RentalSetLocationScreen(
      showDestination: TaxiLocationController.destinationTripTypes.contains(locationController.tripType),
      editDestination: request == EditSearchSummarySheet.editDestination,
    ));
    if(mounted) {
      _openEditSheet();
    }
  }

  Future<void> _openFilter() async {
    final TaxiHomeController homeController = Get.find<TaxiHomeController>();
    final String filterBefore = homeController.filterSignature;

    final dynamic applied = await Get.bottomSheet(
      const VehicleSearchFilterSheet(),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
    if(!mounted) {
      return;
    }
    // The sheet writes each choice straight into the controller, so one closed on the cross still
    // leaves the filter changed — a reset above all. The results follow whatever it left behind.
    if(applied == true || homeController.filterSignature != filterBefore) {
      _reload(fromFilter: true);
    }
  }

  // A fresh set of results read from wherever the old ones were left off makes no sense.
  void _reload({bool fromFilter = false}) {
    if(_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    Get.find<TaxiHomeController>().getSelectedCars(
      offset: 1, reload: true, fromFilter: fromFilter, fromTripSetup: true,
    );
  }

  void _loadMore() {
    final TaxiHomeController homeController = Get.find<TaxiHomeController>();
    final SelectedCarsModel? cars = homeController.selectedCarsModel;
    if(cars == null || homeController.isLoadingMore) {
      return;
    }
    final bool atEnd = _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200;
    final int loaded = cars.vehicles?.length ?? 0;
    if(atEnd && loaded < (cars.totalSize ?? 0)) {
      homeController.getSelectedCars(offset: (cars.offset ?? 1) + 1, fromTripSetup: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).disabledColor.withValues(alpha: 0.08),
      body: SafeArea(child: Column(children: [

        GetBuilder<TaxiLocationController>(builder: (locationController) {
          return _header(context, locationController);
        }),

        GetBuilder<TaxiHomeController>(builder: (homeController) {
          final SelectedCarsModel? cars = homeController.selectedCarsModel;
          final List<VehicleModel> vehicles = cars?.vehicles ?? [];

          return Expanded(child: Column(children: [
            _countRow(context, cars?.totalSize),

            Expanded(child: cars == null
                ? const Center(child: CircularProgressIndicator())
                : vehicles.isEmpty
                ? Center(child: Text(
                    'no_vehicle_found'.tr,
                    style: robotoRegular.copyWith(color: Theme.of(context).disabledColor),
                  ))
                : ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                    itemCount: vehicles.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                    itemBuilder: (context, index) => VehicleCardWidget(vehicleModel: vehicles[index], fromTripSetup: true),
                  ),
            ),
          ]));
        }),
      ])),
    );
  }

  Widget _header(BuildContext context, TaxiLocationController locationController) {
    return Container(
      color: Theme.of(context).cardColor,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: Row(children: [
        InkWell(
          onTap: () => Get.back(),
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, size: 18),
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.location_on_outlined, size: 16),
            const SizedBox(width: 2),

            Expanded(child: Text(
              locationController.fromAddress?.address ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
            )),
          ]),

          Text(
            _tripLabel(locationController), maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
          ),
        ])),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        InkWell(
          onTap: _editSearch,
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle,
            ),
            child: const Icon(Icons.edit_outlined, size: 18),
          ),
        ),
      ]),
    );
  }

  Widget _countRow(BuildContext context, int? total) {
    return Container(
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          const Divider(height: 0.5),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Dimensions.paddingSizeDefault, 0, Dimensions.paddingSizeDefault, Dimensions.paddingSizeSmall,
            ),
            child: Row(children: [
              Expanded(child: Text(
                '${total ?? 0} ${'vehicle_found'.tr}',
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
              )),

              InkWell(
                onTap: _openFilter,
                customBorder: const CircleBorder(),
                child: Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                  child: Icon(Icons.tune, size: 22, color: Theme.of(context).textTheme.bodyLarge?.color),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // The trip the results are priced for: when it starts, and how long or how far it runs.
  String _tripLabel(TaxiLocationController locationController) {
    final DateTime? start = locationController.finalTripDateTime;
    final String when = start == null ? '' : DateConverter.tripDateTimeLabel(start);

    final String type = locationController.tripType;
    if(!TaxiLocationController.destinationTripTypes.contains(type)) {
      return '$when  |  ${locationController.tripDuration} ${TaxiLocationController.durationUnitOf(type).tr} ${'trip'.tr}';
    }
    return '$when  |  ${(type == 'round_way' ? 'round_trip' : 'one_way_trip').tr}';
  }
}

// SUMMARY
// The vehicles that can be booked for the trip set up on the home card: the pickup and trip it was
// searched for, how many were found, and a page of results that grows as the list is scrolled, reloaded
// whenever the trip or the filter behind them changes. A search edit closed without updating is put back.
