import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/wallet/controllers/wallet_controller.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/history_list_card_widget.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import '../../../common/widgets/history_item_widget.dart';

class WalletHistoryWidget extends StatelessWidget {
  const WalletHistoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<WalletController>(
      builder: (walletController) {
        List<PopupMenuEntry> entryList = [];
        String filterName = '';

        for(int i=0; i < walletController.walletFilterList.length; i++){
          entryList.add(PopupMenuItem<int>(value: i, child: Text(
            walletController.walletFilterList[i].title!.tr,
            style: robotoMedium.copyWith(
              color: walletController.walletFilterList[i].value == walletController.type
                  ? Theme.of(context).textTheme.bodyMedium!.color : Theme.of(context).disabledColor,
            ),
          )));
          if(walletController.walletFilterList[i].value == walletController.type) {
            filterName = walletController.walletFilterList[i].title!.tr;
          } else if(walletController.type == 'all') {
            filterName = '';
          }
        }

        return Column(children: [
          Padding(
            padding: EdgeInsets.only(top: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeExtraSmall : Dimensions.paddingSizeExtraLarge),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  'wallet_history'.tr,
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.text),
                ),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                Text(
                  filterName,
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).primaryColor),
                ),

              ]),

              PopupMenuButton<dynamic>(
                offset: const Offset(-20, 20),
                itemBuilder: (BuildContext context) => entryList,
                onSelected: (dynamic value) {
                  walletController.setWalletFilerType(walletController.walletFilterList[value].value!);
                  walletController.getWalletTransactionList('1', false, walletController.type);
                },
                padding: const EdgeInsets.symmetric(horizontal: 2),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(Dimensions.radiusDefault)),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                    color: t.card,
                    border: Border.all(color: t.cardBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: Dimensions.paddingSizeDefault, right: Dimensions.paddingSizeSmall, top: 6, bottom: 6),
                    child: Row(children: [
                      Text(
                        'filter'.tr,
                        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text),
                      ),

                      Icon(Icons.arrow_drop_down, size: 20, color: t.textSecondary),
                    ]),
                  ),
                ),
              ),

            ]),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          walletController.transactionList != null ? walletController.transactionList!.isNotEmpty ? HistoryListCard(
            itemCount: walletController.transactionList!.length,
            itemBuilder: (context, index) => HistoryItemWidget(index: index, fromWallet: true, data: walletController.transactionList),
          ) : NoDataScreen(text: 'no_data_found'.tr) : const HistoryShimmerCard(),

          walletController.isLoading ? const Center(child: Padding(
            padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: CircularProgressIndicator(),
          )) : const SizedBox(),


        ]);
      }
    );
  }
}

// SUMMARY
// Wallet history section of the wallet page: a heading with a filter menu, then the transactions in an outlined
// card, with a placeholder while loading and a bottom loader while more pages arrive.
