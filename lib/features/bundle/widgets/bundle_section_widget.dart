import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/title_widget.dart';
import 'package:sixam_mart/features/bundle/controllers/bundle_controller.dart';
import 'package:sixam_mart/features/bundle/domain/models/bundle_model.dart';
import 'package:sixam_mart/features/bundle/widgets/bundle_card_widget.dart';
import 'package:sixam_mart/util/dimensions.dart';

class BundleSectionWidget extends StatelessWidget {
  const BundleSectionWidget({super.key});

  static const double _cardWidth = 168;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BundleController>(builder: (bundleController) {
      final List<Bundle>? bundles = bundleController.homeBundles;

      if(bundles == null || bundles.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
          child: TitleWidget(title: 'bundle_items'.tr),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        SizedBox(
          height: BundleCardWidget.heightOf(context, width: _cardWidth),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            itemCount: bundles.length,
            separatorBuilder: (context, index) => const SizedBox(width: Dimensions.paddingSizeDefault),
            itemBuilder: (context, index) => BundleCardWidget(bundle: bundles[index], width: _cardWidth),
          ),
        ),

      ]);
    });
  }
}

// SUMMARY
// Home section that lists bundle offers in a horizontal row under a shared section heading.
