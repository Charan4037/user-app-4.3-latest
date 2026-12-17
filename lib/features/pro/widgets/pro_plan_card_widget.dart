import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/pro/domain/models/pro_plan_model.dart';
import 'package:sixam_mart/features/pro/widgets/pro_benefit_items.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class ProPlanCardWidget extends StatelessWidget {
  final ProPlanModel? model;
  const ProPlanCardWidget({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final List<Map<String, String>> benefitItems = ProBenefitItems.fromPlanBenefits(model?.benefits);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: Color.lerp(t.brand, Colors.black, 0.78),
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge * 1.2),
      ),
      child: Column(children: [
        Container(
          height: 68, width: 68,
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall + 2),
          decoration: const BoxDecoration(color: Color(0xFFFFC107), shape: BoxShape.circle),
          child: Image.asset(Images.proPlanCrown, color: Colors.white, fit: BoxFit.contain),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Text(
          model?.proBrand ?? 'sixammart_pro'.tr, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeOverLarge, color: Colors.white),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

        Text(
          'save_more_on_every_order'.tr, textAlign: TextAlign.center,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white70),
        ),

        if(benefitItems.isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeLarge),
          Divider(color: Colors.white.withValues(alpha: 0.14), height: 1),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          ...benefitItems.map((item) => _BenefitRow(title: item['title']!, subtitle: item['subtitle']!, accent: t.brand)),
        ],
      ]),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accent;
  const _BenefitRow({required this.title, required this.subtitle, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          margin: const EdgeInsets.only(top: 1),
          height: 22, width: 22,
          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          child: const Icon(Icons.check, color: Colors.white, size: 14),
        ),
        const SizedBox(width: Dimensions.paddingSizeDefault),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white)),
          if(subtitle.isNotEmpty) Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(subtitle, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white70, height: 1.35)),
          ),
        ])),
      ]),
    );
  }
}

// SUMMARY
// Pro plan hero card on the subscription page: the crown badge, the Pro brand name and tagline, and the list of
// savings the plan gives, on a deep green background that reads the same in light and dark.
