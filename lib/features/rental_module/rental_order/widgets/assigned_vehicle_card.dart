import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class AssignedVehicleCard extends StatefulWidget {
  final List<String> licensePlates;
  const AssignedVehicleCard({super.key, required this.licensePlates});

  @override
  State<AssignedVehicleCard> createState() => _AssignedVehicleCardState();
}

class _AssignedVehicleCardState extends State<AssignedVehicleCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('assigned_vehicle'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
              const SizedBox(height: 2),

              Text(
                'here_you_will_see_the_assigned_vehicle_all_information'.tr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
              ),
            ])),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall - 1),
              decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
              child: Icon(
                _isExpanded ? Icons.expand_less : Icons.expand_more,
                color: Theme.of(context).disabledColor,
              ),
            ),
          ]),
        ),

        if(_isExpanded)
          ...widget.licensePlates.map((String plate) => Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
            child: Row(children: [
              Text(
                'license_number'.tr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor),
              ),
              const Spacer(),

              Text(plate, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
            ]),
          )),
      ]),
    );
  }
}

// SUMMARY
// The assigned vehicle card under a booked vehicle: collapsed it says the assignment details live
// here, and opened it lists the license plate of every vehicle the provider has assigned to that
// line of the trip.
