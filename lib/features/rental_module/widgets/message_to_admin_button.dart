import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/features/order/widgets/support_reason_bottom_sheet.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class MessageToAdminButton extends StatelessWidget {
  final int tripId;
  const MessageToAdminButton({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return Center(child: TextButton(
      onPressed: () => Get.bottomSheet(
        SupportReasonBottomSheet(orderId: null, tripId: tripId),
        backgroundColor: Colors.transparent, isScrollControlled: true,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const CustomAssetImageWidget(Images.chatSupport, height: 20, width: 20),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),

        Flexible(child: RichText(text: TextSpan(children: [
          TextSpan(
            text: '${'message_to'.tr} ',
            style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyMedium!.color),
          ),
          TextSpan(
            text: Get.find<SplashController>().configModel!.businessName,
            style: robotoMedium.copyWith(color: Colors.blue, fontSize: Dimensions.fontSizeDefault, decoration: TextDecoration.underline),
          ),
        ]), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis)),
      ]),
    ));
  }
}

// SUMMARY
// The "Message to <business name>" link on a rental trip's details. It opens the support-reason sheet for the trip,
// which then starts a chat with the admin.
