
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/features/rental_module/home/controllers/taxi_home_controller.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_category_model.dart';
import 'package:sixam_mart/features/rental_module/widgets/trip_duration_stepper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class VehicleSearchFilterSheet extends StatefulWidget {
  const VehicleSearchFilterSheet({super.key});

  // 'relevance' is this app's word for no sort at all; only the two the API knows are ever sent.
  static const Map<String, String> _sortOptions = <String, String>{
    'relevance': TaxiHomeController.relevanceSort,
    'price_low_to_high': 'asc',
    'price_high_to_low': 'desc',
  };
  static const List<String> _transmissions = <String>['automatic', 'semi_automatic', 'manual'];
  static const List<int> _ratings = <int>[0, 2, 3, 4, 5];
  static const int _collapsedCategoryCount = 5;

  @override
  State<VehicleSearchFilterSheet> createState() => _VehicleSearchFilterSheetState();
}

class _VehicleSearchFilterSheetState extends State<VehicleSearchFilterSheet> {
  final Set<String> _closedSections = <String>{};
  final TextEditingController _minController = TextEditingController();
  final TextEditingController _maxController = TextEditingController();
  bool _showEveryCategory = false;
  late double _ceiling;
  late RangeValues _priceRange;

  @override
  void initState() {
    super.initState();
    final TaxiHomeController homeController = Get.find<TaxiHomeController>();

    _ceiling = homeController.priceCeiling > 0 ? homeController.priceCeiling : 1000;
    _priceRange = RangeValues(
      homeController.minPrice.clamp(0, _ceiling),
      homeController.maxPrice > 0 ? homeController.maxPrice.clamp(0, _ceiling) : _ceiling,
    );
    _writePriceFields();

    if(homeController.vehicleCategoryModel == null) {
      homeController.getVehicleCategoryList();
    }
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).top,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: GetBuilder<TaxiHomeController>(builder: (homeController) {
        return Column(children: [
          // The sheet route strips the top inset, so the status bar height is read from the view.
          SizedBox(height: MediaQueryData.fromView(View.of(context)).padding.top),

          _header(context),
          Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),

          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              _section(context, 'sort_by'.tr, Column(
                  children: VehicleSearchFilterSheet._sortOptions.entries.map((MapEntry<String, String> option) =>
                  _optionRow(context, option.key.tr, homeController.sortBy == option.value, isRadio: true,
                      onTap: () => homeController.setSortBy(option.value))).toList())),

              _section(context, 'categories'.tr, _categories(context, homeController)),

              _section(context, 'seating_capacity'.tr, Padding(
                padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                child: TripDurationStepper(
                  duration: _seatCount(homeController),
                  onChanged: homeController.setSeatingCapacity,
                ),
              )),

              _section(context, 'transmission'.tr, Column(children: VehicleSearchFilterSheet._transmissions.map((String type) =>
                  _optionRow(context, type.tr, homeController.transmissionTypes.contains(type),
                      onTap: () => homeController.addOrRemoveTransmission(type))).toList())),

              _section(context, 'price_range'.tr, _priceSection(context)),

              _section(context, 'ratings'.tr, _ratingChips(context, homeController)),

              _section(context, 'colling'.tr, Column(children: [
                _optionRow(context, 'air_conditioned'.tr, homeController.airCondition,
                    onTap: homeController.toggleAirCondition),
                _optionRow(context, 'no_air_conditioned'.tr, homeController.nonAirCondition,
                    onTap: homeController.toggleNonAirCondition),
              ]), showDivider: false),
            ]),
          )),

          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: SafeArea(top: false, child: Row(children: [
              Expanded(child: CustomButton(
                buttonText: 'reset'.tr,
                radius: Dimensions.radiusDefault,
                color: Theme.of(context).disabledColor.withValues(alpha: 0.12),
                textColor: Theme.of(context).textTheme.bodyLarge?.color,
                onPressed: () => _reset(homeController),
              )),
              const SizedBox(width: Dimensions.paddingSizeDefault),

              Expanded(child: CustomButton(
                buttonText: 'filter'.tr,
                radius: Dimensions.radiusDefault,
                onPressed: () {
                  homeController.setMinAndMaxPrice(_priceRange.start, _priceRange.end, willUpdate: false);
                  Get.back(result: true);
                },
              )),
            ])),
          ),
        ]);
      }),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge, horizontal: Dimensions.paddingSizeDefault),
      child: Row(children: [
        Expanded(child: Text('filter_data'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge))),

        InkWell(
          onTap: () => Get.back(),
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.12), shape: BoxShape.circle,
            ),
            child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
        ),
      ]),
    );
  }

  Widget _section(BuildContext context, String title, Widget child, {bool showDivider = true}) {
    final bool isOpen = !_closedSections.contains(title);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      InkWell(
        onTap: () => setState(() => isOpen ? _closedSections.add(title) : _closedSections.remove(title)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
          child: Row(children: [
            Expanded(child: Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                size: 22, color: Theme.of(context).disabledColor,
              ),
            ),
          ]),
        ),
      ),

      if(isOpen) child,

      if(showDivider)
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Divider(height: 5, color: Theme.of(context).disabledColor.withValues(alpha: 0.8), ),
        ),
    ]);
  }

  Widget _optionRow(BuildContext context, String label, bool isSelected, {required VoidCallback onTap, bool isRadio = false}) {
    final Color accent = Theme.of(context).primaryColor;

    return CustomInkWell(
      onTap: onTap,
      radius: Dimensions.radiusSmall,
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      child: Row(children: [
        Expanded(child: Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault))),

        if(isRadio)
          Container(
            height: 20, width: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isSelected ? accent : Theme.of(context).disabledColor.withValues(alpha: 0.4), width: 2),
            ),
            child: isSelected ? Center(child: Container(
              height: 10, width: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
            )) : null,
          )
        else
          Container(
            height: 20, width: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              color: isSelected ? accent : Colors.transparent,
              border: Border.all(color: isSelected ? accent : Theme.of(context).disabledColor.withValues(alpha: 0.4), width: 1.5),
            ),
            child: isSelected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
          ),
      ]),
    );
  }

  Widget _categories(BuildContext context, TaxiHomeController homeController) {
    final List<Vehicles> categories = homeController.vehicleCategoryModel?.vehicles ?? <Vehicles>[];
    if(categories.isEmpty) {
      return const SizedBox();
    }

    final int shown = _showEveryCategory
        ? categories.length : categories.length.clamp(0, VehicleSearchFilterSheet._collapsedCategoryCount);
    final int hidden = categories.length - shown;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ...categories.take(shown).map((Vehicles category) => _optionRow(
        context, category.name ?? '', homeController.selectedCategoryIds.contains(category.id),
        onTap: () => homeController.addOrRemoveCategory(category.id!),
      )),

      if(hidden > 0 || _showEveryCategory)
        Center(child: TextButton(
          onPressed: () => setState(() => _showEveryCategory = !_showEveryCategory),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(
              _showEveryCategory ? 'see_less'.tr : '${'see'.tr} $hidden ${'more'.tr}',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.blue),
            ),
            Icon(
              _showEveryCategory ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 18, color: Theme.of(context).primaryColor,
            ),
          ]),
        )),
    ]);
  }

  Widget _priceSection(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: _priceField(context, 'min'.tr, _minController, isMin: true)),
        const SizedBox(width: Dimensions.paddingSizeDefault),
        Expanded(child: _priceField(context, 'max'.tr, _maxController, isMin: false)),
      ]),

      RangeSlider(
        min: 0, max: _ceiling,
        values: _priceRange,
        activeColor: Theme.of(context).primaryColor,
        inactiveColor: Theme.of(context).disabledColor.withValues(alpha: 0.25),
        onChanged: (RangeValues values) => setState(() {
          _priceRange = values;
          _writePriceFields();
        }),
      ),

      Padding(
        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(PriceConverter.convertPrice(0, forTaxi: true),
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
          Text(PriceConverter.convertPrice(_ceiling, forTaxi: true),
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
        ]),
      ),
    ]);
  }

  Widget _priceField(BuildContext context, String label, TextEditingController controller, {required bool isMin}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
      const SizedBox(height: Dimensions.paddingSizeExtraSmall),

      TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeSmall,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            borderSide: BorderSide(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            borderSide: BorderSide(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
          ),
        ),
        onChanged: (String value) => _readPriceField(value, isMin: isMin),
      ),
    ]);
  }

  Widget _ratingChips(BuildContext context, TaxiHomeController homeController) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Row(children: VehicleSearchFilterSheet._ratings.map((int rating) {
        final bool isSelected = homeController.rating == rating;

        return Expanded(child: Padding(
          padding: const EdgeInsets.only(right: Dimensions.paddingSizeExtraSmall),
          child: InkWell(
            onTap: () => homeController.setRating(rating),
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                rating == 0 ? 'all'.tr : rating == 5 ? 'only_5'.tr : '$rating+',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ),
          ),
        ));
      }).toList()),
    );
  }

  int _seatCount(TaxiHomeController homeController) {
    return int.tryParse(homeController.selectedSeatingCapacity.firstOrNull ?? '') ?? 1;
  }

  void _writePriceFields() {
    _minController.text = _priceRange.start.round().toString();
    _maxController.text = _priceRange.end.round().toString();
  }

  // Typed bounds are held to the slider's range, and to each other, so the two cannot cross.
  void _readPriceField(String value, {required bool isMin}) {
    final double? typed = double.tryParse(value);
    if(typed == null) {
      return;
    }
    setState(() {
      _priceRange = isMin
          ? RangeValues(typed.clamp(0, _priceRange.end), _priceRange.end)
          : RangeValues(_priceRange.start, typed.clamp(_priceRange.start, _ceiling));
    });
  }

  void _reset(TaxiHomeController homeController) {
    homeController.resetFilter(_ceiling, false);
    setState(() {
      _priceRange = RangeValues(0, _ceiling);
      _showEveryCategory = false;
      _writePriceFields();
    });
  }
}

// SUMMARY
// Full-height sheet of everything the vehicle search can be narrowed by — how results are ordered,
// the categories, seats, transmission, price range, rating and cooling — and closes asking for the
// search to run again once the customer applies it.
