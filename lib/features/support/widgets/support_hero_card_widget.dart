import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class SupportHeroCard extends StatelessWidget {
  final VoidCallback onGetInTouch;
  const SupportHeroCard({super.key, required this.onGetInTouch});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color surface = Color.lerp(t.brand, Colors.black, 0.78)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        border: Border.all(color: Colors.white.withValues(alpha: t.dark ? 0.16 : 0.04)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('contact_for_support'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: Colors.white)),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Text(
              'support_description'.tr.replaceAll('\n', ''),
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white.withValues(alpha: 0.75), height: 1.4),
            ),
          ])),
          const SizedBox(width: Dimensions.paddingSizeDefault),

          Container(
            height: 64, width: 64,
            decoration: BoxDecoration(color: t.brand.withValues(alpha: 0.28), borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
            child: const Icon(Icons.forum_outlined, size: 32, color: Colors.white),
          ),
        ]),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        SizedBox(
          width: double.infinity, height: 48,
          child: ElevatedButton(
            onPressed: onGetInTouch,
            style: ElevatedButton.styleFrom(
              elevation: 0, shape: const StadiumBorder(),
              backgroundColor: Colors.white, foregroundColor: surface,
            ),
            child: Text('contact_us'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: surface)),
          ),
        ),
      ]),
    );
  }
}

// SUMMARY
// Dark "we're here to help" card at the top of Help & Support. Shows the support title and description with a chat
// badge and a white pill button that starts a call to support.
