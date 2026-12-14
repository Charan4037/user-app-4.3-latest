import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DepositSheetShell extends StatelessWidget {
  final Widget child;
  final Widget? bottom;
  const DepositSheetShell({super.key, required this.child, this.bottom});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).top,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: Column(children: [
        SizedBox(height: Platform.isIOS ? 40 : 16),

        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Row(children: [
            Expanded(child: Text('deposit_request'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),

            InkWell(
              onTap: () => Get.back(),
              customBorder: const CircleBorder(),
              child: Container(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
            ),
          ]),
        ),
        Divider(height: 1, thickness: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),

        Expanded(child: child),

        ?bottom,
      ]),
    );
  }
}

// SUMMARY
// The full height frame every deposit request sheet sits in: its title, close button and the rule
// under them, with room for a pinned action at the bottom.
