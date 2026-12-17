import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/pro/controllers/pro_controller.dart';
import 'package:sixam_mart/features/pro/domain/models/pro_plan_model.dart';
import 'package:sixam_mart/features/pro/widgets/pro_payment_bottom_sheet_widget.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';

class ProPlanSelectorWidget extends StatefulWidget {
  final List<PlanItem> plans;
  final int? currentPlanId;
  final bool isRenewal;
  final VoidCallback? onCancel;
  const ProPlanSelectorWidget({super.key,
    required this.plans, this.currentPlanId, this.isRenewal = false, this.onCancel,
  });

  @override
  State<ProPlanSelectorWidget> createState() => _ProPlanSelectorWidgetState();
}

class _ProPlanSelectorWidgetState extends State<ProPlanSelectorWidget> {
  int _selectedPlanIndex = 0;
  late ScrollController _durationScrollController;
  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  @override
  void initState() {
    super.initState();
    _durationScrollController = ScrollController();
    _durationScrollController.addListener(_updateScrollButtons);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollButtons());
  }

  @override
  void dispose() {
    _durationScrollController.dispose();
    super.dispose();
  }

  void _updateScrollButtons() {
    setState(() {
      _canScrollLeft = _durationScrollController.offset > 0;
      _canScrollRight = _durationScrollController.offset < _durationScrollController.position.maxScrollExtent;
    });
  }

  void _scrollDuration(bool isLeft) {
    const scrollAmount = 100.0;
    final newOffset = isLeft
        ? (_durationScrollController.offset - scrollAmount).clamp(0.0, _durationScrollController.position.maxScrollExtent)
        : (_durationScrollController.offset + scrollAmount).clamp(0.0, _durationScrollController.position.maxScrollExtent);
    _durationScrollController.animateTo(newOffset, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color buttonColor = t.brand;
    final int selectedPlanIndex = _getSelectedPlanIndex(widget.plans);
    final PlanItem? selectedPlan = widget.plans.isNotEmpty ? widget.plans[selectedPlanIndex] : null;
    final List<MapEntry<int, PlanItem>> selectedDurationPlans = selectedPlan != null ? _getSelectedDurationPlans(widget.plans, selectedPlan) : [];
    final List<MapEntry<int, PlanItem>> durationPlans = _getUniqueDurationPlans(widget.plans);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (durationPlans.isNotEmpty) ...[
          _buildDurationSelector(context, durationPlans, widget.plans, buttonColor),
          const SizedBox(height: Dimensions.paddingSizeLarge),
        ],

        if (selectedDurationPlans.length > 1) ...[
          _buildPlanList(context, selectedDurationPlans),
          const SizedBox(height: Dimensions.paddingSizeLarge),
        ],

        _buildPriceRow(context, selectedPlan, buttonColor),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        Row(children: [
          if(widget.onCancel != null) ...[
            Expanded(child: OutlinedButton(
              onPressed: widget.onCancel,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: BorderSide(color: t.fieldBorder),
                shape: const StadiumBorder(),
              ),
              child: Text('back'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text)),
            )),
            const SizedBox(width: Dimensions.paddingSizeSmall),
          ],
          Expanded(flex: 2, child: _buildSubscribeButton(context, selectedPlan, buttonColor, widget.onCancel)),
        ]),
      ],
    );
  }

  Widget _buildDurationSelector(BuildContext context, List<MapEntry<int, PlanItem>> durationPlans, List<PlanItem> plans, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('select_duration'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: ProfileTokens.of(context).text)),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge * 2),
                color: ProfileTokens.of(context).fieldFill,
                border: Border.all(color: ProfileTokens.of(context).fieldBorder),
              ),
              child: SingleChildScrollView(
                controller: _durationScrollController,
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(durationPlans.length, (index) {
                    final MapEntry<int, PlanItem> durationPlan = durationPlans[index];
                    final bool isSelected = _getDurationKey(plans[_selectedPlanIndex]) == _getDurationKey(durationPlan.value);
                    return Padding(
                      padding: EdgeInsets.only(right: index < durationPlans.length - 1 ? Dimensions.paddingSizeExtraSmall : 0),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedPlanIndex = durationPlan.key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
                          decoration: BoxDecoration(
                            color: isSelected ? color : Colors.transparent,
                            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge * 2),
                          ),
                          child: Text(
                            _getDurationKey(durationPlan.value),
                            textAlign: TextAlign.center,
                            style: robotoBold.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: isSelected ? Colors.white : ProfileTokens.of(context).textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            if(_canScrollLeft) Positioned(
              left: 0, top: 0, bottom: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () => _scrollDuration(true),
                  child: Container(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
                    child: Icon(Icons.chevron_left, size: 18, color: color),
                  ),
                ),
              ),
            ),
            if(_canScrollRight) Positioned(
              right: 0, top: 0, bottom: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () => _scrollDuration(false),
                  child: Container(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
                    child: Icon(Icons.chevron_right, size: 18, color: color),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlanList(BuildContext context, List<MapEntry<int, PlanItem>> plans) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: plans.length,
      separatorBuilder: (context, index) => const SizedBox(height: Dimensions.paddingSizeSmall),
      itemBuilder: (context, index) {
        final MapEntry<int, PlanItem> entryItem = plans[index];
        final bool isSelected = _selectedPlanIndex == entryItem.key;
        final ProfileTokens t = ProfileTokens.of(context);
        return InkWell(
          onTap: () => setState(() => _selectedPlanIndex = entryItem.key),
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(
              color: isSelected ? t.brand.withValues(alpha: 0.08) : null,
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
              border: Border.all(color: isSelected ? t.brand : t.fieldBorder, width: isSelected ? 1.6 : 1.2),
            ),
            child: Row(
              children: [
                Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, size: 22, color: isSelected ? t.brand : t.chevron),
                const SizedBox(width: Dimensions.paddingSizeSmall),

                Expanded(child: Text(entryItem.value.planName ?? '', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text))),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Text(
                  PriceConverter.convertPrice(entryItem.value.price ?? 0),
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.text),
                ),
                Text(
                  ' / ${entryItem.value.durationLabel ?? ''}',
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriceRow(BuildContext context, PlanItem? plan, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(plan?.planName ?? '', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: ProfileTokens.of(context).text), maxLines: 1, overflow: TextOverflow.ellipsis,)),
          const  SizedBox(width: Dimensions.paddingSizeSmall,),

          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: PriceConverter.convertPrice(plan?.price),
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: ProfileTokens.of(context).text),
                ),
                TextSpan(
                  text: ' / ${plan?.durationLabel ?? ''}',
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: ProfileTokens.of(context).textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscribeButton(BuildContext context, PlanItem? plan, Color? buttonColor, VoidCallback? onCancel) {
    bool isRenew = widget.isRenewal && plan?.id == widget.currentPlanId;
    String buttonText = 'subscribe_now'.tr;
    if (plan?.planType == ProPlanType.freeTrial) {
      buttonText = 'start_free_trial'.tr;
    } else if (isRenew) {
      buttonText = 'renew_subscription'.tr;
    } else if (widget.isRenewal) {
      buttonText = 'shift_plan'.tr;
    }

    return GetBuilder<ProController>(builder: (proController) {
      return ElevatedButton(
        onPressed: proController.isSubscribeLoading || plan == null ? null : () {
          onCancel?.call();
          _onSubscribePressed(context, plan, isRenew);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
          shape: const StadiumBorder(),
          elevation: 0,
        ),
        child: proController.isSubscribeLoading ? SizedBox(
          height: 20, width: 20,
          child: CircularProgressIndicator(color: Theme.of(context).cardColor, strokeWidth: 2),
        ) : Text(buttonText, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white)),
      );
    });
  }

  void _onSubscribePressed(BuildContext context, PlanItem plan, bool isRenew) {
    if ((plan.price ?? 0) <= 0) {
      Get.find<ProController>().subscribePlan(plan, 'free_trial', 'free_trial', isRenew);
      return;
    }
    if (ResponsiveHelper.isDesktop(context)) {
      Get.dialog(Dialog(backgroundColor: Colors.transparent, child: ProPaymentBottomSheetWidget(plan: plan, isRenew: isRenew)));
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => ProPaymentBottomSheetWidget(plan: plan, isRenew: isRenew),
      );
    }
  }

  int _getSelectedPlanIndex(List<PlanItem> plans) {
    if (_selectedPlanIndex < plans.length) return _selectedPlanIndex;
    _selectedPlanIndex = 0;
    return _selectedPlanIndex;
  }

  List<MapEntry<int, PlanItem>> _getUniqueDurationPlans(List<PlanItem> plans) {
    final List<MapEntry<int, PlanItem>> durationPlans = [];
    final Set<String> keys = {};
    for (int index = 0; index < plans.length; index++) {
      final String key = _getDurationKey(plans[index]);
      if (keys.add(key)) {
        durationPlans.add(MapEntry(index, plans[index]));
      }
    }
    return durationPlans;
  }

  List<MapEntry<int, PlanItem>> _getSelectedDurationPlans(List<PlanItem> plans, PlanItem selectedPlan) {
    final String selectedDuration = _getDurationKey(selectedPlan);
    final List<MapEntry<int, PlanItem>> result = [];
    for (int index = 0; index < plans.length; index++) {
      if (_getDurationKey(plans[index]) == selectedDuration) {
        result.add(MapEntry(index, plans[index]));
      }
    }
    return result;
  }

  String _getDurationKey(PlanItem plan) {
    return plan.durationLabel?.trim().isNotEmpty == true ? plan.durationLabel! : (plan.duration?.toString() ?? '');
  }
}

// SUMMARY
// Plan chooser on the subscription page: a duration switch, the plans for that duration, the price of the chosen one
// and the subscribe, renew or shift button, with a back button when renewing.
