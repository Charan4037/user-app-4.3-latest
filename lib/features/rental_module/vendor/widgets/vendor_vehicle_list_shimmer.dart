import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/util/dimensions.dart';

/// Loading state for the vehicle list on the provider details page, shown while the list is
/// first fetched, searched, filtered or re-categorised. Each tile traces a full-width
/// [VechicleCardWidget]: image, provider row, name, price and feature chips.
class VendorVehicleListShimmer extends StatelessWidget {
  final int itemCount;
  const VendorVehicleListShimmer({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    final Color bar = Theme.of(context).disabledColor.withValues(alpha: 0.15);

    return Column(children: List.generate(itemCount, (index) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
      child: _VehicleTileShimmer(bar: bar),
    )));
  }
}

class _VehicleTileShimmer extends StatelessWidget {
  final Color bar;
  const _VehicleTileShimmer({required this.bar});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      duration: const Duration(seconds: 2),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Container(
          width: double.infinity, height: 160,
          decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(children: [
              Container(height: 18, width: 18, decoration: BoxDecoration(color: bar, shape: BoxShape.circle)),
              const SizedBox(width: 4),
              _ShimmerBlock(height: 10, width: 110, color: bar),
            ]),
            const SizedBox(height: 6),

            _ShimmerBlock(height: 14, width: 170, color: bar),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            _ShimmerBlock(height: 9, width: 60, color: bar),
            const SizedBox(height: 2),

            _ShimmerBlock(height: 14, width: 90, color: bar),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Row(children: [
              _ShimmerBlock(height: 20, width: 62, color: bar),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              _ShimmerBlock(height: 20, width: 52, color: bar),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              _ShimmerBlock(height: 20, width: 70, color: bar),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  final double height;
  final double width;
  final Color color;
  const _ShimmerBlock({required this.height, required this.width, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height, width: width,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
    );
  }
}

