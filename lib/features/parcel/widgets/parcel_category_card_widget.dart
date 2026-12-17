import 'package:flutter/material.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ParcelCategoryCardWidget extends StatelessWidget {
  final String image;
  final String itemName;
  final String description;
  final int colorIndex;
  final Function? onTap;
  const ParcelCategoryCardWidget({
    super.key,
    required this.image,
    required this.itemName,
    required this.description,
    required this.colorIndex,
    this.onTap,
  });

  static const List<Color> _accents = [
    Color(0xFFF2A900),
    Color(0xFF5C6BC0),
    Color(0xFF2E9E6B),
    Color(0xFFD94B63),
  ];

  static SliverGridDelegateWithFixedCrossAxisCount gridDelegate(bool isDesktop) =>
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 3 : 2,
        crossAxisSpacing: isDesktop ? Dimensions.paddingSizeLarge : Dimensions.paddingSizeSmall + 2,
        mainAxisSpacing: isDesktop ? Dimensions.paddingSizeLarge : Dimensions.paddingSizeSmall + 2,
        mainAxisExtent: isDesktop ? 170 : 158,
      );

  @override
  Widget build(BuildContext context) {
    final ProfileTokens tokens = ProfileTokens.of(context);
    final Color accent = _accents[colorIndex % _accents.length];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [accent.withValues(alpha: tokens.dark ? 0.30 : 0.20), accent.withValues(alpha: tokens.dark ? 0.10 : 0.05)],
        ),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        border: Border.all(color: accent.withValues(alpha: 0.30)),
      ),
      child: Stack(children: [
        PositionedDirectional(
          end: -26, top: -26,
          child: Container(height: 104, width: 104, decoration: BoxDecoration(shape: BoxShape.circle, color: accent.withValues(alpha: 0.14))),
        ),

        CustomInkWell(
          onTap: onTap,
          radius: Dimensions.radiusLarge,
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall + 2),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                height: 30, width: 30,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward_rounded, size: 17, color: Colors.white),
              ),
              const Spacer(),

              Container(
                height: 54, width: 54,
                decoration: BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                alignment: Alignment.center,
                child: CustomImage(
                  image: image, width: 34, height: 34,
                  cacheWidth: ImageCacheHelper.pixels(context, 34),
                ),
              ),
            ]),
            const Spacer(),

            Text(
              itemName,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: tokens.text),
            ),
            const SizedBox(height: 2),

            Text(
              description,
              maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: tokens.textSecondary),
            ),
          ]),
        ),
      ]),
    );
  }
}

// SUMMARY
// Card for one parcel type on the parcel home. Shows a tinted icon tile, the type name and a short description, and starts the send flow when tapped.
