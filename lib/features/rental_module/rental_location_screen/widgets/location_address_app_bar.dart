import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart/features/location/widgets/location_search_dialog_widget.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class LocationAddressAppBar extends StatelessWidget implements PreferredSizeWidget {
  final TaxiLocationController controller;
  final GoogleMapController? mapController;
  const LocationAddressAppBar({super.key, required this.controller, required this.mapController});

  @override
  Widget build(BuildContext context) {
    final Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color iconBg = Theme.of(context).disabledColor.withValues(alpha: 0.1);

    final bool isForm = controller.isFormSelected;
    final String text = isForm ? controller.formTextEditingController.text : controller.toTextEditingController.text;
    final String hint = isForm ? 'enter_pickup'.tr : 'enter_destination'.tr;
    final bool isEmpty = text.isEmpty;

    return AppBar(
      backgroundColor: Theme.of(context).cardColor,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: AbsorbPointer(
        absorbing: controller.isButtonClick,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: Dimensions.paddingSizeExtraSmall),
          child: LocationSearchDialogWidget(
            mapController: mapController,
            fullWidthBar: true,
            pickedLocation: isEmpty ? '' : text,
            leading: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(40),
              child: Container(
                height: 40, width: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(Icons.arrow_back, color: textColor, size: 20),
              ),
            ),
            onSelected: (suggestion) {
              controller.setLocationFromPlace(suggestion.placeId, suggestion.description, controller.isFormSelected, mapController);
            },
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2), width: 1.5),
              ),
              child: Row(children: [

                const Icon(CupertinoIcons.placemark, size: 20),

                const SizedBox(width: Dimensions.paddingSizeSmall),

                Expanded(
                  child: Text(
                    isEmpty ? hint : text,
                    style: robotoRegular.copyWith(
                      color: isEmpty ? Theme.of(context).disabledColor : textColor,
                      fontSize: Dimensions.fontSizeDefault,
                    ),
                    maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.left,
                  ),
                ),

                isEmpty ? const SizedBox() : InkWell(
                  onTap: () {
                    controller.clearAddress(isForm);
                    controller.selectLocationType(isForm: isForm);
                    controller.updateLocationSuggestions(null);
                  },
                  borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
                  child: SizedBox(
                    height: 30, width: 30,
                    child: Icon(Icons.close, size: 18, color: textColor),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}

// SUMMARY
// App bar for the rental map screens showing the one address being picked — pickup or destination,
// whichever is selected — as a search pill that opens place search, with a back button and a clear
// button.
