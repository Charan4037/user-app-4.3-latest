part of '../rental_vehicle_details_screen.dart';

class _RentalRulesSection extends StatefulWidget {
  const _RentalRulesSection({required this.vehicle});

  final VehicleModel vehicle;

  @override
  State<_RentalRulesSection> createState() => _RentalRulesSectionState();
}

class _RentalRulesSectionState extends State<_RentalRulesSection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxiLocationController>(builder: (TaxiLocationController locationController) {
      return _card(context, locationController.isSelfDrive);
    });
  }

  Widget _card(BuildContext context, bool isSelfDrive) {
    final List<_RentalRule> rules = _rules(isSelfDrive);
    if(rules.isEmpty) {
      return const SizedBox();
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, 0),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('rental_rules_and_policies'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),
          _SmallCircleIcon(
            icon: _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            onTap: () => setState(() => _expanded = !_expanded),
          ),
        ]),

        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: !_expanded ? const SizedBox(width: double.infinity)
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  ...rules.map((_RentalRule rule) => _ruleRow(context, rules.indexOf(rule) + 1, rule, rules.length)),

                  ..._banners(context, isSelfDrive),
                ]),
        ),
      ]),
    );
  }

  Widget _ruleRow(BuildContext context, int position, _RentalRule rule, int total) {
    return Padding(
      padding: EdgeInsets.only(bottom: position == total ? 0 : Dimensions.paddingSizeLarge),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 22, width: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle,
          ),
          child: Text('$position', style: robotoMedium.copyWith(
            fontSize: Dimensions.fontSizeExtraSmall, color: Theme.of(context).disabledColor,
          )),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rule.title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
          const SizedBox(height: 2),

          Text(
            rule.description,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
          ),
        ])),
      ]),
    );
  }

  // Only the charges this vehicle actually carries are listed, so the numbering never leaves a gap.
  List<_RentalRule> _rules(bool isSelfDrive) {
    final VehicleOtherCharges? charges = widget.vehicle.otherCharges;
    final List<_RentalRule> rules = <_RentalRule>[];

    if(charges?.extraTimeChargeStatus ?? false) {
      rules.add(_RentalRule('extra_time'.tr, '${'extra_time_rule'.tr}${_extraTimeRate(charges!, isSelfDrive)}'));
    }
    if(charges?.customerBearsTollCost ?? false) {
      rules.add(_RentalRule('toll_and_parking'.tr, 'toll_and_parking_rule'.tr));
    }
    rules.add(_RentalRule('cancellation_policy'.tr, 'cancellation_rule'.tr));

    if(charges?.customerBearsFuelCost ?? false) {
      rules.add(_RentalRule('fuel_your_way'.tr, 'enjoy_the_freedom_to_refuel_as_you_prefer'.tr));
    }
    return rules;
  }

  // What the customer is spared, or must set aside, reads as a note rather than another rule.
  List<Widget> _banners(BuildContext context, bool isSelfDrive) {
    final VehicleOtherCharges? charges = widget.vehicle.otherCharges;
    final List<Widget> banners = <Widget>[];

    if(!(charges?.customerBearsFuelCost ?? false)) {
      banners.add(_banner(
        context, Images.fuelIcon, 'fuel_included'.tr, 'enjoy_your_rental_with_no_extra_fuel_charges'.tr,
        const Color(0xFFFDF4DC),
      ));
    }

    // The deposit is only ever taken on a trip the customer drives themselves.
    if(isSelfDrive && (charges?.securityDepositStatus ?? false)) {
      banners.add(_banner(
        context, Images.depositIcon, 'deposit_required'.tr, 'security_deposit_is_needed_for_this_vehicle'.tr,
        const Color(0xFFEDF2FE),
      ));
    }
    return banners;
  }

  Widget _banner(BuildContext context, String image, String title, String description, Color background) {
    return Container(
      margin: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Get.isDarkMode ? Theme.of(context).disabledColor.withValues(alpha: 0.12) : background,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Row(children: [
        Image.asset(image, height: 36, width: 36),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
          const SizedBox(height: 2),
          Text(
            description,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
          ),
        ])),
      ]),
    );
  }

  // The two flows are charged differently for overtime, so the rate shown is the one in play.
  String _extraTimeRate(VehicleOtherCharges charges, bool isSelfDrive) {
    final double? rate = isSelfDrive ? charges.selfExtraTimeCharge : charges.driverExtraTimeCharge;
    if(rate == null || rate <= 0) {
      return '';
    }
    final String unit = charges.extraTimeChargeUnit ?? 'hour';
    return ' ${PriceConverter.convertPrice(rate, forTaxi: true)}/${unit.tr}';
  }
}

class _RentalRule {
  final String title;
  final String description;
  const _RentalRule(this.title, this.description);
}

// SUMMARY
// The rental rules card on the vehicle details screen. Lists the charges and policies this vehicle
// carries — overtime, tolls, cancellation, fuel, security deposit and round trip stay — numbered in
// the order they apply, and leaves out the ones the provider does not charge.
