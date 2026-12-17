import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class BottomSheetHeaderWidget extends StatelessWidget {
  final String title;
  final VoidCallback? onClose;
  const BottomSheetHeaderWidget({super.key, required this.title, this.onClose});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens tokens = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
      child: Column(children: [
        Container(
          height: 4, width: 40,
          decoration: BoxDecoration(color: tokens.cardBorder, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Row(children: [
          Container(
            height: 18, width: 4,
            decoration: BoxDecoration(color: tokens.brand, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Expanded(
            child: Text(
              title, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: tokens.text),
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          InkWell(
            onTap: onClose ?? () => Get.back(),
            customBorder: const CircleBorder(),
            child: Container(
              height: 34, width: 34,
              decoration: BoxDecoration(color: tokens.fieldFill, shape: BoxShape.circle, border: Border.all(color: tokens.cardBorder)),
              child: Icon(Icons.close_rounded, size: 18, color: tokens.text),
            ),
          ),
        ]),
      ]),
    );
  }
}

// SUMMARY
// Header shared by the parcel bottom sheets. Shows a drag handle, an accent-barred title and a round close button.
