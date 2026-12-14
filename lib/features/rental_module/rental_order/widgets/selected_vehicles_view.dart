import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/helper/taxi_price_helper.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/assigned_vehicle_card.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

const double _thumbInnerWidth = 64 - (3 * 2);
const double _singleThumbInnerWidth = 64 - (2 * 2);

class SelectedVehiclesView extends StatefulWidget {
  final TripDetailsModel trip;
  const SelectedVehiclesView({super.key, required this.trip});

  @override
  State<SelectedVehiclesView> createState() => _SelectedVehiclesViewState();
}

class _SelectedVehiclesViewState extends State<SelectedVehiclesView> {
  bool showCarList = false;

  List<TripDetails> get _tripDetailsList => widget.trip.tripDetails ?? <TripDetails>[];

  @override
  Widget build(BuildContext context) {
    return Column(spacing: Dimensions.paddingSizeSmall, children: [
      if(_tripDetailsList.length > 2 && !showCarList)
        showMultipleView(context, _tripDetailsList),

      if(showCarList || _tripDetailsList.length <= 2)
      ListView.builder(
        scrollDirection: Axis.vertical,
        itemCount: _tripDetailsList.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return TripVehicleCard(tripDetails: _tripDetailsList[index], trip: widget.trip);
        },
      ),

    ]);
  }

  Widget showMultipleView(BuildContext context, List<TripDetails> tripDetailsList) {
    return Row(children: [

      Stack(clipBehavior: Clip.none, children: [
        Container(
          height: 60, width: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(color: Theme.of(context).cardColor, width: 3),
            boxShadow: [BoxShadow(color: Colors.grey.shade50.withValues(alpha: 1), blurRadius: 1, offset: const Offset(0.005, 0.005))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            child: CustomImage(
              image: tripDetailsList[0].vehicleDetails!.thumbnailFullUrl??'',
              cacheWidth: ImageCacheHelper.pixels(context, 64),
              cacheHeight: ImageCacheHelper.pixels(context, 60),
            ),
          ),
        ),

        Positioned(
          left: 40, top: 0, bottom: 0,
          child: Container(
            height: 60, width: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              border: Border.all(color: Theme.of(context).cardColor, width: 3),
              boxShadow: [BoxShadow(color: Colors.grey.shade50.withValues(alpha: 1), blurRadius: 1, offset: const Offset(0.005, 0.005))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              child: CustomImage(image: tripDetailsList[1].vehicleDetails!.thumbnailFullUrl??'', cacheWidth: ImageCacheHelper.pixels(context, _thumbInnerWidth)),
            ),
          ),
        ),

        Positioned(
          left: 80, top: 0, bottom: 0,
          child: Container(
            height: 60, width: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              border: Border.all(color: Theme.of(context).cardColor, width: 3),
              boxShadow: [BoxShadow(color: Colors.grey.shade50.withValues(alpha: 1), blurRadius: 1, offset: const Offset(0.005, 0.005))],
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  child: CustomImage(
                    image: tripDetailsList[2].vehicleDetails!.thumbnailFullUrl??'',
                    fit: BoxFit.cover, height: 60, width: 64,
                    cacheWidth: ImageCacheHelper.pixels(context, _thumbInnerWidth),
                  ),
                ),

                if(tripDetailsList.length > 3)
                  Positioned(
                    top: 0, right: 0, left: 0, bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      ),
                      child: Center(child: Text('${tripDetailsList.length - 3}+', style: robotoBold.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeExtraLarge),)),
                    ),
                  )
              ],
            ),
          ),
        ),
      ]),
      const Spacer(),

      Text(
        '${'total'.tr} ${tripDetailsList.length} ${'vehicle_selected'.tr}',
        style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.8)),
      ), 
      const SizedBox(width: Dimensions.paddingSizeSmall),
      tripDetailsList.length > 2 ? CustomInkWell(
        onTap: () {
          setState(() {
            showCarList = !showCarList;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(50), color: Theme.of(context).primaryColor),
          child: Icon(showCarList ? Icons.keyboard_arrow_up_sharp : Icons.keyboard_arrow_down, size: Dimensions.fontSizeExtraLarge, color: Theme.of(context).cardColor),
        ),
      ) : const SizedBox(),
    ]);
  }
}

class TripVehicleCard extends StatelessWidget {
  final TripDetails tripDetails;
  final TripDetailsModel trip;
  const TripVehicleCard({super.key, required this.tripDetails, required this.trip});

  @override
  Widget build(BuildContext context) {
    final List<String> licensePlates = (tripDetails.licensePlateNumber ?? <String>[])
        .where((String plate) => plate.trim().isNotEmpty).toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 60, width: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              border: Border.all(color: Theme.of(context).cardColor, width: 2),
              boxShadow: [BoxShadow(color: Colors.grey.shade50.withValues(alpha: 1), blurRadius: 1, offset: const Offset(0.005, 0.005))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              child: CustomImage(image: tripDetails.vehicleDetails!.thumbnailFullUrl??'', cacheWidth: ImageCacheHelper.pixels(context, _singleThumbInnerWidth)),
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeDefault),

          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                tripDetails.vehicleDetails!.name ?? '',
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Wrap(
                children: [
                  Text(
                    PriceConverter.convertPrice(TaxiPriceHelper.tripUnitRate(tripDetails, trip), forTaxi: true),
                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                    textDirection: TextDirection.ltr,
                  ),
                  Text(
                    ' /${TaxiPriceHelper.fareUnitOf(trip.tripType)}',
                    style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                  ),
                ],
              ),
            ]),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            ),
            child: Text(
              'Qty : ${tripDetails.quantity}',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
            ),
          ),
        ]),

        // Nothing is assigned until the provider picks the actual cars out of their fleet.
        if(licensePlates.isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeDefault),
          AssignedVehicleCard(licensePlates: licensePlates),
        ],
      ]),
    );
  }

}

// SUMMARY
// The vehicles on a booked trip: a stacked preview that expands to the full list when more than two
// were booked, and one card per vehicle with its thumbnail, name, rate and quantity, followed by the
// assigned vehicle card once the provider has assigned one.
