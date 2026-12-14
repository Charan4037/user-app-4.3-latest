import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:url_launcher/url_launcher_string.dart';

class ProviderContactButtons extends StatelessWidget {
  final Provider provider;
  final int tripId;
  const ProviderContactButtons({super.key, required this.provider, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, spacing: Dimensions.paddingSizeDefault, children: [

      CustomInkWell(
        onTap: () async {
          if(await canLaunchUrlString('tel:${provider.phone}')) {
            launchUrlString('tel:${provider.phone}', mode: LaunchMode.externalApplication);
          } else {
            showCustomSnackBar('${'can_not_launch'.tr} ${provider.phone}');
          }
        },
        child: Image.asset(Images.newCallIcon, height: 20, width: 20),
      ),

      // A guest has no thread to write in, and some providers keep chat off.
      if((provider.chat ?? false) && AuthHelper.isLoggedIn())
        CustomInkWell(
          onTap: () => Get.toNamed(RouteHelper.getChatRoute(
            notificationBody: NotificationBodyModel(orderId: tripId, restaurantId: provider.id, storeId: provider.id),
            user: User(id: provider.id, fName: provider.name, lName: '', imageFullUrl: provider.logoFullUrl),
          )),
          child: Image.asset(Images.chattingIcon, height: 20, width: 20),
        ),
    ]);
  }
}

// SUMMARY
// The call and chat buttons for a trip's provider, used wherever the provider is shown on a trip.
// Calling opens the dialer; chat opens the trip's conversation and is left out for guests and for
// providers who have chat turned off.
