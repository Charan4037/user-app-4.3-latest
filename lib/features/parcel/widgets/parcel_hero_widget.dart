import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ParcelHeroWidget extends StatelessWidget {
  const ParcelHeroWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final Color start = ProfileTokens.of(context).headerColor;
    final Color end = Color.lerp(start, Colors.black, 0.3)!;

    return Container(
      margin: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, 0),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [start, end]),
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      ),
      child: Stack(children: [
        const Positioned(right: -30, top: -34, child: _Ring(size: 130, alpha: 0.10)),
        const Positioned(right: 38, bottom: -46, child: _Ring(size: 96, alpha: 0.08)),

        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall + 2, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.local_shipping_outlined, size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                    Text('parcel'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white)),
                  ]),
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall + 2),

                Text(
                  'send_things_to_your_destination_instantly_and_safely'.tr,
                  maxLines: 3, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeOverLarge, color: Colors.white, height: 1.25),
                ),
              ]),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Container(
              height: 64, width: 64,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: const Icon(Icons.inventory_2_outlined, size: 32, color: Colors.white),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  final double alpha;
  const _Ring({required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size, width: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
    );
  }
}

// SUMMARY
// Gradient banner at the top of the parcel home with a "Parcel" tag, the send-instantly-and-safely headline and a parcel icon.
