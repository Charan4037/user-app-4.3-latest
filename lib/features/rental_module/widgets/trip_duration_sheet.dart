import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/widgets/trip_duration_stepper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class TripDurationSheet extends StatefulWidget {
  const TripDurationSheet({super.key});

  @override
  State<TripDurationSheet> createState() => _TripDurationSheetState();
}

class _TripDurationSheetState extends State<TripDurationSheet> {
  late int _duration = Get.find<TaxiLocationController>().tripDuration;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text('select_trip_duration'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge))),
          InkWell(
            onTap: () => Get.back(),
            customBorder: const CircleBorder(),
            child: Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              decoration: BoxDecoration(
                color: Theme.of(context).disabledColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
          ),
        ]),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

        Text(
          'based_on_this_duration_your_trip_charge_will_be_calculated'.tr,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraOverLarge),

        TripDurationStepper(
          duration: _duration,
          unitLabel: TaxiLocationController.durationUnitOf(Get.find<TaxiLocationController>().tripType),
          onChanged: (int duration) => setState(() => _duration = duration),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraOverLarge),

        CustomButton(
          buttonText: 'confirm'.tr,
          radius: Dimensions.radiusDefault,
          onPressed: () {
            Get.find<TaxiLocationController>().setTripDuration(_duration);
            Get.back();
          },
        ),
      ]),
    );
  }
}

// SUMMARY
// Sheet for choosing how long a rental runs for, in the unit its trip type is charged by, and
// handing the result back to the trip the customer is putting together.
