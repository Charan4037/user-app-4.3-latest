import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/pro/controllers/pro_controller.dart';
import 'package:sixam_mart/features/pro/domain/models/pro_active_offer_model.dart';
import 'package:sixam_mart/features/pro/widgets/pro_subscription_actions_widget.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/module_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ProActiveCardWidget extends StatelessWidget {
  final ProActiveOfferModel? activeOfferModel;
  final VoidCallback? onRenew;
  final List<Map<String, String>>? benefitItemsOverride;
  const ProActiveCardWidget({super.key, required this.activeOfferModel, this.onRenew, this.benefitItemsOverride});

  @override
  Widget build(BuildContext context, ) {
    final ProActivePlanDetails? details = activeOfferModel?.planDetails;
    final ProfileTokens t = ProfileTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: t.cardDecoration(),
          child: Column(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              decoration: BoxDecoration(
                color: Color.lerp(t.brand, Colors.black, 0.78),
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text(
                      details?.planName ?? 'monthly_package'.tr,
                      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge * 2)),
                    child: Text('active'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: const Color(0xFF1B7F4B))),
                  ),
                ]),
                const SizedBox(height: Dimensions.paddingSizeLarge),
                Row(children: [
                  Expanded(child: _buildStatCard(context, 'total_saved'.tr, PriceConverter.convertPrice(details?.totalSaved ?? 0))),
                  const SizedBox(width: Dimensions.paddingSizeDefault),
                  Expanded(child: _buildStatCard(context, ModuleHelper.isRideShareModule() ? 'rides_taken'.tr
                      : ModuleHelper.isBookingModule() ? 'bookings_placed'.tr : 'orders_placed'.tr, '${details?.totalOrders ?? 0}')),
                ]),
              ]),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                border: Border.all(color: t.cardBorder),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('plan_details'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text)),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                _buildDetailRow(context, Icons.calendar_today_outlined, 'active_since'.tr, _formatDate(details?.startAt)),
                _buildDetailRow(context, Icons.calendar_today_outlined, 'expires_on'.tr, _formatDate(details?.endAt)),
                _buildDetailRow(context, Icons.credit_card_outlined, 'days_remaining'.tr, '${details?.daysRemaining ?? 0} ${'days'.tr.toLowerCase()}'),
                _buildDetailRow(context, Icons.account_balance_wallet_outlined, 'paid_by'.tr, _formatPaidBy(details?.paidBy), showDivider: false),
              ]),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            _buildBenefitsSection(context, activeOfferModel?.benefit),

            const SizedBox(height: Dimensions.paddingSizeExtraLarge),
            GetBuilder<ProController>(builder: (proController) {
              return ProSubscriptionActionsWidget(plans: proController.planModel?.plans, onRenew: onRenew);
            }),
          ]),
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white70)),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(value, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white)),
      ]),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String title, String value, {bool showDivider = true}) {
    return Column(children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: ProfileTokens.of(context).brand, size: 22),
        const SizedBox(width: Dimensions.paddingSizeDefault),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: ProfileTokens.of(context).textMuted)),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text(value, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: ProfileTokens.of(context).text)),
        ])),
      ]),
      if (showDivider) Padding(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
        child: Divider(color: ProfileTokens.of(context).divider, height: 1),
      ),
    ]);
  }

  Widget _buildBenefitsSection(BuildContext context, ProActiveBenefit? benefit) {
    final List<Map<String, String>> items = benefitItemsOverride ?? _buildBenefitItems(benefit);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        border: Border.all(color: ProfileTokens.of(context).cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('package_benefits'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: ProfileTokens.of(context).text)),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          if (items.isEmpty)
            _buildNoBenefitsBanner(context)
          else
            ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: ProfileTokens.of(context).brand, shape: BoxShape.circle),
                ),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['title']!, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: ProfileTokens.of(context).text)),
                      if (item['subtitle']!.isNotEmpty)
                        Text(item['subtitle']!, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: ProfileTokens.of(context).textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  // Shown when the active plan has no benefit configured for the current module.
  Widget _buildNoBenefitsBanner(BuildContext context) {
    const Color amber = Color(0xFFF0A52E);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: amber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: amber.withValues(alpha: 0.4)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.info_outline_rounded, color: amber, size: 20),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('no_benefits_available_for_this_module'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: ProfileTokens.of(context).text)),
          const SizedBox(height: 2),

          Text(
            'your_current_pro_plan_does_not_include_savings_for_this_module'.tr,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor, height: 1.4),
          ),
        ])),
      ]),
    );
  }

  List<Map<String, String>> _buildBenefitItems(ProActiveBenefit? benefit) {
    if (benefit == null) return [];
    final type = benefit.type;
    final String minLabel = ModuleHelper.proMinSpendLabel(fallbackKey: 'minimum_order_amount');
    if (type == ProBenefitType.discount && (benefit.percentage != null && benefit.percentage! > 0)) {
      final double pct = benefit.percentage ?? 0;
      final double max = benefit.maxAmount ?? 0;
      return [{
        'title': '${(ModuleHelper.isRideShareModule() ? 'discount_on_all_rides' : 'discount_on_all_orders').tr} (${pct.toStringAsFixed(0)}%)',
        'subtitle': '${'get_up_to'.tr} ${PriceConverter.convertPrice(max)} ${'discount'.tr}${(benefit.minOrderStatus ?? false) ? ', $minLabel ${PriceConverter.convertPrice(benefit.minOrderAmount)}' : ""}',
      }];
    }
    if (type == ProBenefitType.deliveryFee) {
      return [{
        'title': (benefit.offerType == ProOfferType.fullFree) ? 'free_delivery'.tr : 'delivery_fee_discount'.tr,
        'subtitle': (benefit.offerType == ProOfferType.fullFree)
            ? '${'enjoy_unlimited_free_deliveries'.tr}${(benefit.minOrderStatus ?? false) ? ', $minLabel ${PriceConverter.convertPrice(benefit.minOrderAmount)}' : ""}'
            : '${'enjoy'.tr} ${benefit.chargeDiscountPercentage}% ${'discount_on_every_delivery'.tr}${(benefit.minOrderStatus ?? false) ? ', $minLabel ${PriceConverter.convertPrice(benefit.minOrderAmount)}' : ""}',
      }];
    }
    if (type == ProBenefitType.coupon) {
      return [{'title': 'exclusive_coupon_on_order'.tr, 'subtitle': 'unlock_exclusive_coupon_deals'.tr}];
    }
    return [];
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return '';
    return DateConverter.stringToReadableString(date);
  }

  String _formatPaidBy(String? paidBy) {
    if (paidBy == null || paidBy.isEmpty) return '';
    return paidBy.replaceAll('_', ' ').capitalizeFirst ?? paidBy;
  }
}

// SUMMARY
// Active subscription card: the plan name with an Active tag, total saved and orders placed, the plan dates and payer,
// the package benefits, and the cancel and renew buttons.
