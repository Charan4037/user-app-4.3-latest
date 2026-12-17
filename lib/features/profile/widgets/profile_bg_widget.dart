import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/header_top_bar_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';

class ProfileBgWidget extends StatelessWidget {
  final Widget circularImage;
  final Widget mainWidget;
  const ProfileBgWidget({super.key, required this.mainWidget, required this.circularImage});

  @override
  Widget build(BuildContext context) {
    return Column(children: [

      Container(
        width: double.infinity,
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top, bottom: Dimensions.paddingSizeExtraLarge),
        decoration: BoxDecoration(
          color: ProfileTokens.of(context).headerColor,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(Dimensions.radiusExtraLarge * 1.5)),
        ),
        child: Column(children: [
          HeaderTopBar(title: 'update_profile'.tr),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          circularImage,
        ]),
      ),

      Expanded(child: mainWidget),

    ]);
  }
}

// SUMMARY
// Green header of the edit profile screen, from the status bar down: back button and title, then the
// profile picture, with the profile form laid out beneath it.
