import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showCustomBottomSheet({required Widget child, double? height}) {
  Get.bottomSheet(
    ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height ?? MediaQuery.sizeOf(Get.context!).height * 0.8),
      child: child,
    ),
    isScrollControlled: true, useRootNavigator: true,
    backgroundColor: ProfileTokens.of(Get.context!).dialogSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(topLeft: Radius.circular(Dimensions.radiusExtraLarge), topRight: Radius.circular(Dimensions.radiusExtraLarge)),
    ),
  );
}

// SUMMARY
// Opens a rounded bottom sheet on the theme's dialog surface, capped to a given or 80% screen height.
