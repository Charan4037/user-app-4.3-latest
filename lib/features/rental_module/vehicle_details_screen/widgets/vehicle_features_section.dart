part of '../rental_vehicle_details_screen.dart';

class _VehicleFeaturesSection extends StatefulWidget {
  const _VehicleFeaturesSection({required this.vehicle});

  final VehicleModel vehicle;

  @override
  State<_VehicleFeaturesSection> createState() => _VehicleFeaturesSectionState();
}

class _VehicleFeaturesSectionState extends State<_VehicleFeaturesSection> {
  static const int _collapsedCount = 6;

  bool _expanded = true;
  bool _showEveryFeature = false;

  @override
  Widget build(BuildContext context) {
    final List<_VehicleFeature> features = _features();
    if(features.isEmpty) {
      return const SizedBox();
    }

    final int shown = _showEveryFeature ? features.length : features.length.clamp(0, _collapsedCount);
    final int hidden = features.length - shown;

    return Container(
      margin: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, 0),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('vehicle_features'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),
          _SmallCircleIcon(
            icon: _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            onTap: () => setState(() => _expanded = !_expanded),
          ),
        ]),

        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: !_expanded ? const SizedBox(width: double.infinity)
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  // Two to a row, so a long label wraps inside its half rather than pushing the next one.
                  for(int row = 0; row < shown; row += 2)
                    Padding(
                      padding: EdgeInsets.only(bottom: row + 2 >= shown ? 0 : Dimensions.paddingSizeLarge),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: _featureTile(context, features[row])),
                        const SizedBox(width: Dimensions.paddingSizeSmall),
                        Expanded(child: row + 1 < shown ? _featureTile(context, features[row + 1]) : const SizedBox()),
                      ]),
                    ),

                  if(hidden > 0 || _showEveryFeature)
                    Center(child: TextButton(
                      onPressed: () => setState(() => _showEveryFeature = !_showEveryFeature),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(
                          _showEveryFeature ? 'see_less'.tr : '${'see'.tr} $hidden ${'more'.tr}',
                          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.blueAccent),
                        ),
                        Icon(
                          _showEveryFeature ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                          size: 18, color: Colors.blueAccent,
                        ),
                      ]),
                    )),
                ]),
        ),
      ]),
    );
  }

  Widget _featureTile(BuildContext context, _VehicleFeature feature) {
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Container(
        height: 32, width: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: feature.image != null
            ? Image.asset(feature.image!, height: 16, width: 16, color: Theme.of(context).disabledColor)
            : Icon(feature.icon, size: 16, color: Theme.of(context).disabledColor),
      ),
      const SizedBox(width: Dimensions.paddingSizeSmall),

      Expanded(child: Text(
        feature.label,
        maxLines: 2, overflow: TextOverflow.ellipsis,
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
      )),
    ]);
  }

  // Only what this vehicle actually reports, so the grid never shows an empty or unit-only label.
  List<_VehicleFeature> _features() {
    final VehicleModel vehicle = widget.vehicle;
    final List<_VehicleFeature> features = <_VehicleFeature>[];

    if(vehicle.airCondition != null) {
      features.add(_VehicleFeature(
        label: vehicle.airCondition! ? 'air_conditioning'.tr : 'no_air_conditioned'.tr,
        image: Images.taxiACIcon,
      ));
    }
    _addCount(features, vehicle.seatingCapacity, 'seats'.tr, image: Images.taxiSeatIcon);
    _addText(features, vehicle.transmissionType?.toTitleCase(), image: Images.taxiAutomaticIcon);
    _addText(features, vehicle.fuelType?.toTitleCase(), image: Images.taxiPetrolIcon);
    _addCount(features, vehicle.engineCapacity, 'cc_engine'.tr, image: Images.taxiLiterIcon);
    _addCount(features, vehicle.enginePower, 'hp_power'.tr, icon: Icons.bolt_outlined);
    _addCount(features, vehicle.bagCapacity?.toString(), 'bags'.tr, icon: Icons.luggage_outlined);
    _addText(features, vehicle.type?.toTitleCase(), image: Images.taxiCarSideIcon);
    _addText(features, vehicle.model, icon: Icons.directions_car_outlined);
    _addText(features, vehicle.brand?.name, icon: Icons.verified_outlined);

    return features;
  }

  void _addText(List<_VehicleFeature> features, String? value, {String? image, IconData? icon}) {
    if(value == null || value.trim().isEmpty) {
      return;
    }
    features.add(_VehicleFeature(label: value.trim(), image: image, icon: icon));
  }

  // A measurement the vehicle reports as zero is not a feature of it, and reads as a broken tile.
  void _addCount(List<_VehicleFeature> features, String? value, String unit, {String? image, IconData? icon}) {
    final double? count = double.tryParse(value?.trim() ?? '');
    if(count == null || count <= 0) {
      return;
    }
    features.add(_VehicleFeature(label: '${value!.trim()} $unit', image: image, icon: icon));
  }
}

class _VehicleFeature {
  final String label;
  final String? image;
  final IconData? icon;
  const _VehicleFeature({required this.label, this.image, this.icon});
}

// SUMMARY
// The vehicle features card on the details screen. Lists what the vehicle reports about itself —
// cooling, seats, transmission, fuel, engine, power, bags, type, model and brand — two to a row,
// showing the first six until the customer asks for the rest.
