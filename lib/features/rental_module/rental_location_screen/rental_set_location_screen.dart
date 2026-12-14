import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/features/address/controllers/address_controller.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/location/domain/models/prediction_model.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/rental_pick_location_screen.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/widgets/rider_address_input_field.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RentalSetLocationScreen extends StatefulWidget {
  final bool showDestination;
  final bool editDestination;
  const RentalSetLocationScreen({super.key, this.showDestination = false, this.editDestination = false});

  @override
  State<RentalSetLocationScreen> createState() => _RentalSetLocationScreenState();
}

class _RentalSetLocationScreenState extends State<RentalSetLocationScreen> {
  // Null until the customer picks a tab, so the screen can open on whichever one has addresses.
  int? _selectedTab;
  // A trip that still needs its destination is edited there, whichever row opened the screen.
  late final bool _editingDestination = widget.editDestination
      || (widget.showDestination && Get.find<TaxiLocationController>().toAddress == null);

  @override
  void initState() {
    super.initState();

    final TaxiLocationController locationController = Get.find<TaxiLocationController>();
    locationController.selectLocationType(isForm: !_editingDestination, willUpdate: false);
    locationController.updateLocationSuggestions(null, notify: false);
    locationController.formTextEditingController.text =
        locationController.fromAddress?.address ?? AddressHelper.getUserAddressFromSharedPref()?.address ?? '';
    locationController.toTextEditingController.text = locationController.toAddress?.address ?? '';
    locationController.getHistoryAddresses();
    locationController.loadCurrentLocationAddress();

    // A signed out customer has no saved addresses, so there is nothing to ask the server for.
    if(AuthHelper.isLoggedIn() && Get.find<AddressController>().addressList == null) {
      Get.find<AddressController>().getAddressList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Blended, not translucent: a see-through page shows the screen behind it while it animates in.
      backgroundColor: Color.alphaBlend(
        Theme.of(context).disabledColor.withValues(alpha: 0.08), Theme.of(context).cardColor,
      ),
      appBar: CustomAppBar(title: 'set_location'.tr),
      body: GetBuilder<TaxiLocationController>(builder: (locationController) {
        return Column(children: [
          const SizedBox(height: Dimensions.paddingSizeDefault),

          _field(context, locationController, icon: Icons.location_on_outlined, isPickup: true),

          if(widget.showDestination) ...[
            const SizedBox(height: Dimensions.paddingSizeSmall),
            _field(context, locationController, icon: CupertinoIcons.paperplane, isPickup: false),
          ],
          const SizedBox(height: Dimensions.paddingSizeDefault),

          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Dimensions.paddingSizeDefault, 0, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault,
            ),
            // What is being typed takes the screen over: it answers at the top, and the ways of
            // picking an address another way wait until the search is dropped.
            child: locationController.locationSuggestions != null
                ? _card(context, child: _suggestionList(context, locationController))
                : Column(children: [
                    _card(context, child: Column(children: [
                      _setOnMapRow(context),
                      Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.15)),
                      _currentLocationRow(context, locationController),
                    ])),
                    const SizedBox(height: Dimensions.paddingSizeDefault),

                    _card(context, child: _addressSection(context, locationController)),
                  ]),
          )),
        ]);
      }),
    );
  }

  Widget _field(BuildContext context, TaxiLocationController locationController, {required IconData icon, required bool isPickup}) {
    final bool isEditing = isPickup != _editingDestination;
    final TextEditingController text = isPickup
        ? locationController.formTextEditingController : locationController.toTextEditingController;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.15)),
      ),
      child: Row(children: [
        Icon(icon, size: 20, color: Theme.of(context).disabledColor),
        Expanded(child: RiderAddressInputField(
          isFormAddress: isPickup, mapController: null, showInMapView: false, searchOnEdit: true,
          // An address that is already there is left alone; only an empty field asks to be filled.
          autofocus: isEditing && text.text.isEmpty,
        )),
      ]),
    );
  }

  Widget _suggestionList(BuildContext context, TaxiLocationController locationController) {
    final List<PredictionModel> suggestions = locationController.locationSuggestions!;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('suggestions'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
      const SizedBox(height: Dimensions.paddingSizeSmall),

      if(suggestions.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
          child: Center(child: Text(
            'no_address_found'.tr,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
          )),
        )
      else
        ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: suggestions.length,
          itemBuilder: (context, index) => CustomInkWell(
            onTap: () => _openOnMap(locationController, suggestions[index]),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
              child: Row(children: [
                Icon(Icons.location_on_outlined, size: 20, color: Theme.of(context).disabledColor),
                const SizedBox(width: Dimensions.paddingSizeSmall),

                Expanded(child: Text(
                  suggestions[index].description ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
                )),
              ]),
            ),
          ),
        ),
    ]);
  }

  // A searched address is confirmed on the map, and the pin there is what goes back to the booking.
  Future<void> _openOnMap(TaxiLocationController locationController, PredictionModel suggestion) async {
    await locationController.setLocationFromPlace(
      suggestion.placeId, suggestion.description, locationController.isFormSelected, null,
    );
    locationController.updateLocationSuggestions(null, notify: false);

    Get.to(() => const RentalPickLocationScreen());
  }

  Widget _card(BuildContext context, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      child: child,
    );
  }

  Widget _setOnMapRow(BuildContext context) {
    return CustomInkWell(
      onTap: () => Get.to(() => const RentalPickLocationScreen()),
      radius: Dimensions.radiusDefault,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
        child: Row(children: [
          Icon(Icons.location_on_outlined, size: 22, color: Theme.of(context).disabledColor),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Expanded(child: Text('set_on_map'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault))),
          const Icon(Icons.arrow_forward, size: 20),
        ]),
      ),
    );
  }

  Widget _currentLocationRow(BuildContext context, TaxiLocationController locationController) {
    final String? currentAddress = locationController.currentLocationAddress;

    return CustomInkWell(
      onTap: () async {
        await locationController.getCurrentLocation(null);
        Get.back();
      },
      radius: Dimensions.radiusDefault,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
        child: Row(children: [
          Icon(Icons.my_location_outlined, size: 22, color: Theme.of(context).disabledColor),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('current_location'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),

            if(currentAddress != null && currentAddress.isNotEmpty)
              Text(
                currentAddress, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
              ),
          ])),
        ]),
      ),
    );
  }

  Widget _addressSection(BuildContext context, TaxiLocationController locationController) {
    final bool showSaved = AuthHelper.isLoggedIn();
    final List<AddressModel> recent = locationController.historyAddress ?? [];

    // Wraps the tabs too, so the opening tab is decided again once the saved addresses arrive.
    return GetBuilder<AddressController>(builder: (addressController) {
      final List<AddressModel> saved = addressController.addressList ?? [];
      // Nothing recent to offer opens on the addresses the customer does have, until they pick
      // a tab themselves and that choice stands however empty it is.
      final int openOn = _selectedTab ?? (recent.isEmpty && saved.isNotEmpty ? 1 : 0);
      final bool recentSelected = !showSaved || openOn == 0;

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _tab(context, label: 'recent'.tr, isSelected: recentSelected, onTap: () => setState(() => _selectedTab = 0)),

          if(showSaved) ...[
            const SizedBox(width: Dimensions.paddingSizeSmall),
            _tab(context, label: 'saved'.tr, isSelected: !recentSelected, onTap: () => setState(() => _selectedTab = 1)),
          ],
        ]),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        if(recentSelected)
          _addressList(context, locationController, recent, 'no_recent_address_found'.tr)
        else
          _addressList(context, locationController, saved, 'no_saved_address_found'.tr),
      ]);
    });
  }

  Widget _addressList(BuildContext context, TaxiLocationController locationController, List<AddressModel> addresses, String emptyMessage) {
    if(addresses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
        child: Center(child: Text(
          emptyMessage,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
        )),
      );
    }

    return Column(children: addresses.take(10).map((AddressModel address) => CustomInkWell(
      onTap: () async {
        await locationController.setSuggestionAddress(address, null);
        Get.back();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
        child: Row(children: [
          Container(
            height: 26, width: 26,
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle,
            ),
            child: Icon(
              address.addressType == 'home' ? Icons.home_outlined : Icons.location_on_outlined,
              size: 16, color: Theme.of(context).disabledColor,
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Expanded(child: Text(
            address.address ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
          )),
        ]),
      ),
    )).toList());
  }

  Widget _tab(BuildContext context, {required String label, required bool isSelected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).disabledColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        ),
        child: Text(label, style: robotoMedium.copyWith(
          fontSize: Dimensions.fontSizeSmall,
          color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
        )),
      ),
    );
  }
}

// SUMMARY
// Picks the pickup, and on a trip that is driven somewhere the destination too, from a search, the
// map, the current position or an address already used or saved — and hands it back to the screen
// that asked rather than carrying on into the booking flow.
