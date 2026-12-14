import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:sixam_mart/common/widgets/paginated_list_view.dart';
import 'package:sixam_mart/features/rental_module/common/enums/trip_status_enum.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_model.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/status_tag.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/screens/taxi_order_details_screen.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/taxi_order_shimmer_widget.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class TripOrderViewWidget extends StatelessWidget {
  final bool isRunning;
  const TripOrderViewWidget({super.key, required this.isRunning});

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: GetBuilder<TaxiOrderController>(builder: (taxiOrderController) {
        TripModel? tripModel;
        if(taxiOrderController.tripModel != null && taxiOrderController.tripHistoryModel != null) {
          tripModel = isRunning ? taxiOrderController.tripModel : taxiOrderController.tripHistoryModel;
        }

        return tripModel != null ? tripModel.trips!.isNotEmpty ? RefreshIndicator(
          onRefresh: () async {
            if(isRunning) {
              await taxiOrderController.getTripList(1, isUpdate: true, isRunning: true);
            }else {
              await taxiOrderController.getTripList(1, isUpdate: true, isRunning: false);
            }
          },
          child: SingleChildScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 60),
            child: PaginatedListView(
              scrollController: scrollController,
              onPaginate: (int? offset) {
                if(isRunning) {
                  taxiOrderController.getTripList(offset!, isUpdate: true);
                }else {
                  taxiOrderController.getTripList(offset!, isUpdate: true, isRunning: false);
                }
              },
              totalSize: isRunning ? taxiOrderController.tripModel!.totalSize : taxiOrderController.tripHistoryModel!.totalSize,
              offset: isRunning ? taxiOrderController.tripModel!.offset : taxiOrderController.tripHistoryModel!.offset,
              itemView: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisSpacing: Dimensions.paddingSizeLarge,
                  mainAxisSpacing: 0,
                  mainAxisExtent: 128,
                  crossAxisCount: ResponsiveHelper.isMobile(context) ? 1 : 2,
                ),
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                padding: ResponsiveHelper.isDesktop(context) ? const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge) : const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                itemCount: tripModel.trips!.length,
                itemBuilder: (context, index) {

                  final TripDetailsModel trip = tripModel!.trips![index];

                  return CustomInkWell(
                    onTap: () => Get.to(() => TaxiOrderDetailsScreen(tripId: trip.id!)),
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        ClipOval(child: CustomImage(
                          image: _vehicleImage(trip),
                          height: 48, width: 48, fit: BoxFit.cover,
                          cacheWidth: ImageCacheHelper.pixels(context, 48),
                          cacheHeight: ImageCacheHelper.pixels(context, 48),
                        )),
                        const SizedBox(width: Dimensions.paddingSizeSmall),

                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            _vehicleName(trip), maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                          ),
                          const SizedBox(height: 2),

                          Row(children: [
                            Flexible(child: Text(
                              '${_tripKind(trip)} #${trip.id}', maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                            )),
                            const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                            if(trip.tripStatus != null)
                              StatusTag(label: trip.tripStatus!.tr, color: TripStatusEnumColor.of(trip.tripStatus), background: TripStatusEnumColor.backgroundOf(trip.tripStatus)),
                          ]),
                          const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Container(
                              height: 24, width: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.location_on_outlined, size: 14, color: Theme.of(context).disabledColor),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                            Expanded(child: RichText(
                              maxLines: 2, overflow: TextOverflow.ellipsis,
                              text: TextSpan(children: [
                                if(_pickupType(trip) != null)
                                  TextSpan(text: '${_pickupType(trip)} : ', style: robotoMedium.copyWith(
                                    fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
                                  )),

                                TextSpan(text: trip.pickupLocation?.locationName ?? '', style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
                                )),
                              ]),
                            )),
                          ]),
                        ])),
                        const SizedBox(width: Dimensions.paddingSizeSmall),

                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(
                            PriceConverter.convertPrice(trip.tripAmount ?? 0, forTaxi: true),
                            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge), textDirection: TextDirection.ltr,
                          ),
                          const SizedBox(height: Dimensions.paddingSizeSmall),

                          CustomButton(
                            buttonText: 'details'.tr,
                            width: 86, height: 34,
                            fontSize: Dimensions.fontSizeSmall,
                            radius: Dimensions.radiusDefault,
                            onPressed: () => Get.to(() => TaxiOrderDetailsScreen(tripId: trip.id!)),
                          ),
                        ]),
                      ]),

                      (index == tripModel.trips!.length-1) ? const SizedBox() : Padding(
                        padding: const EdgeInsets.only(left: 60),
                        child: Divider(
                          color: Theme.of(context).disabledColor, height: Dimensions.paddingSizeLarge,
                        ),
                      ),

                    ]),
                  );
                },),
            ),
          ),
        ) : NoDataScreen(text: 'no_order_found'.tr, showFooter: true) : TaxiOrderShimmerWidget(taxiOrderController: taxiOrderController);
      }),
    );
  }

  // A trip's own vehicle is what the customer booked; the provider only stands in when the line
  // carries no vehicle snapshot.
  String _vehicleImage(TripDetailsModel trip) {
    final String? thumbnail = trip.tripDetails?.isNotEmpty ?? false
        ? trip.tripDetails!.first.vehicleDetails?.thumbnailFullUrl : null;
    return thumbnail ?? trip.provider?.logoFullUrl ?? '';
  }

  String _vehicleName(TripDetailsModel trip) {
    final String? name = trip.tripDetails?.isNotEmpty ?? false
        ? trip.tripDetails!.first.vehicleDetails?.name : null;
    return name ?? trip.provider?.name ?? '';
  }

  String _tripKind(TripDetailsModel trip) => (trip.drivenBy == 'self' ? 'self_trip' : 'driver_trip').tr;

  // Pickup is labelled by the kind of place the customer saved it as, when they saved one.
  String? _pickupType(TripDetailsModel trip) {
    final String? type = trip.pickupLocation?.locationType;
    return type == null || type.isEmpty || type.startsWith('other') ? null : type.tr;
  }
}
