import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/transaction_model.dart';
import 'package:sixam_mart/common/widgets/profile_icon_tile_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class HistoryItemWidget extends StatelessWidget {
  final int index;
  final bool fromWallet;
  final List<Transaction>? data;
  const HistoryItemWidget({super.key, required this.index, required this.fromWallet, required this.data});

  static const Set<String> _walletDebitTypes = {
    'order_place', 'partial_payment', 'ride_booking', 'service_booking', 'trip_booking', 'pro_subscription',
  };

  static bool isWalletDebit(String? transactionType) => _walletDebitTypes.contains(transactionType);

  String _description(Transaction transaction) {
    switch(transaction.transactionType) {
      case 'add_fund':
        final double bonus = transaction.adminBonus ?? 0;
        return '${'added_via'.tr} ${(transaction.reference ?? '').replaceAll('_', ' ')} ${bonus != 0 ? '(${'bonus'.tr} = $bonus)' : ''}';
      case 'partial_payment':
        return _withOrderId('spend_on_order'.tr, transaction.reference);
      case 'loyalty_point':
        return 'converted_from_loyalty_point'.tr;
      case 'referrer':
        return 'earned_by_referral'.tr;
      case 'order_place':
      case 'trip_booking':
      case 'rental_deposit_refund':
      case 'CashBack':
        return _withOrderId(transaction.transactionType!.tr, transaction.reference);
      default:
        return (transaction.transactionType ?? '').tr;
    }
  }

  // The reference on order driven entries is the order or trip id.
  String _withOrderId(String label, String? reference) {
    if(reference == null || reference.isEmpty) {
      return label;
    }
    return '$label # $reference';
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Transaction transaction = data![index];
    final bool isDebit = fromWallet ? isWalletDebit(transaction.transactionType) : transaction.transactionType == 'point_to_wallet';
    final Color tone = isDebit ? Theme.of(context).colorScheme.error : Colors.green;
    // Wallet rows can lack credit, debit and admin_bonus, so each defaults to zero rather than throwing.
    final String amount = fromWallet
        ? '${isDebit ? '-' : '+'} ${PriceConverter.convertPrice((isDebit ? (transaction.debit ?? 0) : (transaction.credit ?? 0)) + (transaction.adminBonus ?? 0))}'
        : '${isDebit ? '-' : '+'}${((isDebit ? transaction.debit : transaction.credit) ?? 0).toStringAsFixed(0)}';

    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Row(children: [
          ProfileIconTile(icon: isDebit ? Icons.north_east_rounded : Icons.south_west_rounded, color: tone, size: 40),
          const SizedBox(width: Dimensions.paddingSizeDefault),

          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(
                  amount, textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.text),
                )),

                if(!fromWallet) ...[
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                  Text('points'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted)),
                ],
              ]),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),

              Text(
                _description(transaction),
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted),
                maxLines: 2, overflow: TextOverflow.ellipsis,
              ),
            ]),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Flexible(
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(
                // The created_at value can be missing or unparseable, so the date is left blank then.
                transaction.createdAt != null ? DateConverter.dateToDateAndTimeAm(transaction.createdAt!) : '',
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: t.textMuted),
                maxLines: 1, overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),

              Text(
                isDebit ? 'debit'.tr : 'credit'.tr,
                style: robotoSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: tone),
                maxLines: 1, overflow: TextOverflow.ellipsis,
              ),
            ]),
          ),
        ]),
      ),

      if(index != data!.length - 1) Divider(height: 1, thickness: 1, indent: 72, color: t.divider),
    ]);
  }
}

// SUMMARY
// One row of a wallet or loyalty point history: an arrow tile showing whether the entry took money out or put it in,
// the signed amount, what it was for (with the order or trip it belongs to), the date and a debit or credit label.
