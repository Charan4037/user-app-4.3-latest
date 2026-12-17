import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/loyalty/controllers/loyalty_controller.dart';
import 'package:sixam_mart/common/widgets/history_item_widget.dart';
import 'package:sixam_mart/common/widgets/history_list_card_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';

class LoyaltyHistoryWidget extends StatelessWidget {
  const LoyaltyHistoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoyaltyController>(
      builder: (loyaltyController) {

        return Column(children: [
          Padding(
            padding: EdgeInsets.only(top: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeExtraSmall : Dimensions.paddingSizeExtraLarge),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

              Text(
                'point_history'.tr,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: ProfileTokens.of(context).text),
              ),

              const SizedBox(),

            ]),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          loyaltyController.transactionList != null ? loyaltyController.transactionList!.isNotEmpty ? HistoryListCard(
            itemCount: loyaltyController.transactionList!.length,
            itemBuilder: (context, index) => HistoryItemWidget(index: index, fromWallet: false, data: loyaltyController.transactionList),
          ) : NoDataScreen(text: 'no_data_found'.tr) : const HistoryShimmerCard(),

          loyaltyController.isLoading ? const Center(child: Padding(
            padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: CircularProgressIndicator(),
          )) : const SizedBox(),

          const SizedBox(height: 90),
        ]);
      }
    );
  }
}

// SUMMARY
// Point history section of the loyalty page: a heading, then the point entries in an outlined card, with a
// placeholder while loading and a bottom loader while more pages arrive.
