import 'package:get/get.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:flutter/material.dart';

class TitleWidget extends StatelessWidget {
  final String title;
  final Function? onTap;
  final String? image;
  final double? titleFontSize;
  final double? seeAllFontSize;
  final bool seeAllUnderline;
  final Color? fontColor;
  const TitleWidget({
    super.key,
    required this.title,
    this.onTap,
    this.image,
    this.titleFontSize,
    this.seeAllFontSize,
    this.seeAllUnderline = false,
    this.fontColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool ltr = Get.find<LocalizationController>().isLtr;
    // The pharmacy home keeps its own heading look, without the accent bar.
    final bool isPharmacy =
        Get.find<SplashController>().module?.moduleType ==
        AppConstants.pharmacy;

    final Color brand = Theme.of(context).primaryColor;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Shrink-wrap when a parent gives no width, otherwise the flexible title cannot be laid out.
        final bool bounded = constraints.hasBoundedWidth;
        return Row(
          mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isPharmacy)
                    Container(
                      width: 4,
                      height: 18,
                      margin: const EdgeInsets.only(
                        right: Dimensions.paddingSizeSmall,
                      ),
                      decoration: BoxDecoration(
                        color: brand,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: robotoBold.copyWith(
                        color:
                            fontColor ??
                            Theme.of(context).textTheme.bodyLarge!.color,
                        fontSize:
                            titleFontSize ?? Dimensions.fontSizeExtraLarge,
                        height: isPharmacy ? 1.1 : null,
                        letterSpacing: isPharmacy ? -0.72 : null,
                      ),
                    ),
                  ),
                  if (image != null) ...[
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Image.asset(image!, height: 20, width: 20),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              InkWell(
                onTap: onTap as void Function()?,
                borderRadius: BorderRadius.circular(
                  Dimensions.radiusExtraLarge,
                ),
                child: Container(
                  margin: EdgeInsets.only(
                    left: ltr ? Dimensions.paddingSizeSmall : 0,
                    right: ltr ? 0 : Dimensions.paddingSizeSmall,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeSmall + 2,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: brand.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(
                      Dimensions.radiusExtraLarge,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'see_all'.tr,
                        style: robotoBold.copyWith(
                          fontSize:
                              (seeAllFontSize ?? Dimensions.fontSizeSmall),
                          color: brand,
                          decoration: seeAllUnderline
                              ? TextDecoration.underline
                              : TextDecoration.none,
                        ),
                      ),
                      Icon(
                        ltr
                            ? Icons.chevron_right_rounded
                            : Icons.chevron_left_rounded,
                        size: 16,
                        color: brand,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// SUMMARY
// Section heading with a brand accent bar and an optional "See all" pill. Used above lists and carousels across the app.
