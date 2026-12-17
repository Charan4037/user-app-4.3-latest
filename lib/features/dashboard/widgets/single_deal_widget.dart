import 'package:flutter/material.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class SingleDealWidget extends StatelessWidget {
  final String title;
  final String subTitle;
  final Function? onTap;
  final String? image;

  const SingleDealWidget({super.key, required this.title, required this.subTitle, this.onTap, this.image});

  @override
  Widget build(BuildContext context) {
    final Color start = ProfileTokens.of(context).headerColor;
    final Color end = Color.lerp(start, Colors.black, 0.3)!;

    return GestureDetector(
      onTap: () => onTap?.call(),
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault - 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [start, end]),
        ),
        child: Row(
          children: [
            Container(
              height: 44, width: 44,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: CustomAssetImageWidget(image ?? Images.fireIcon, height: 26, width: 26),
            ),
            const SizedBox(width: Dimensions.paddingSizeDefault),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Container(
              height: 32, width: 32,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), shape: BoxShape.circle),
              child: const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

// SUMMARY
// Promo banner on a brand-colour gradient with a round icon, title, subtitle and an arrow. Used for offers and help prompts on the module homes.
