import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart/common/controllers/theme_controller.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/location/widgets/permission_dialog_widget.dart';
import 'package:sixam_mart/features/rental_module/custom/custom_floating_action_button.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/widgets/animated_map_icon_extended.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/widgets/animated_map_icon_minimized.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/widgets/location_address_app_bar.dart';
import 'package:sixam_mart/helper/debouncer.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';

class RentalPickLocationScreen extends StatefulWidget {
  const RentalPickLocationScreen({super.key});

  @override
  State<RentalPickLocationScreen> createState() => _RentalPickLocationScreenState();
}

class _RentalPickLocationScreenState extends State<RentalPickLocationScreen> {
  final Debouncer _idleDebouncer = Debouncer(delay: const Duration(milliseconds: AppConstants.idleDebounceDuration));
  GoogleMapController? _mapController;
  CameraPosition? _cameraPosition;
  double _currentZoomLevel = 16;
  late final bool _isPickup = Get.find<TaxiLocationController>().isFormSelected;

  @override
  void dispose() {
    _mapController?.dispose();
    _idleDebouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxiLocationController>(builder: (taxiLocationController) {
      final bool outOfZone = _isPickup && !taxiLocationController.inZone;

      return Scaffold(
        appBar: LocationAddressAppBar(controller: taxiLocationController, mapController: _mapController),
        body: Stack(children: [

          GoogleMap(
            mapType: MapType.normal,
            zoomControlsEnabled: false,
            initialCameraPosition: CameraPosition(target: _startingPoint(taxiLocationController), zoom: _currentZoomLevel),
            onMapCreated: (GoogleMapController controller) => _mapController = controller,
            onCameraMove: (CameraPosition cameraPosition) => _cameraPosition = cameraPosition,
            onCameraMoveStarted: () {
              _idleDebouncer.cancel();
              taxiLocationController.updateCameraMovingStatus(true);
              taxiLocationController.disableButton();
            },
            onCameraIdle: () {
              taxiLocationController.updateCameraMovingStatus(false);
              _idleDebouncer.run(() {
                if(!mounted) return;
                taxiLocationController.updatePosition(_cameraPosition?.target, _isPickup, _mapController);
              });
            },
            style: Get.isDarkMode ? Get.find<ThemeController>().darkMap : Get.find<ThemeController>().lightMapTaxi,
          ),

          Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            if(taxiLocationController.isCameraMoving)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                ),
                child: Text('is_this_your_location'.tr, style: TextStyle(color: Colors.white, fontSize: Dimensions.fontSizeDefault, fontWeight: FontWeight.w500)),
              ),

            Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.pickMapIconSize * 0.65),
              child: taxiLocationController.isCameraMoving ? const AnimatedMapIconExtended() : const AnimatedMapIconMinimised(),
            ),
          ])),

          Positioned(right: 16, bottom: GetPlatform.isIOS ? 120 : 100,
            child: Column(children: [

              CustomFloatingActionButton(
                icon: Icons.add, heroTag: 'rental_pick_add_button',
                onTap: () {
                  _currentZoomLevel++;
                  _mapController?.animateCamera(CameraUpdate.zoomTo(_currentZoomLevel));
                },
              ),

              CustomFloatingActionButton(
                icon: Icons.remove, heroTag: 'rental_pick_remove_button',
                onTap: () {
                  _currentZoomLevel--;
                  _mapController?.animateCamera(CameraUpdate.zoomTo(_currentZoomLevel));
                },
              ),

              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).cardColor),
                child: FloatingActionButton(
                  heroTag: 'rental_pick_my_location_button',
                  backgroundColor: Theme.of(context).cardColor,
                  onPressed: () => _checkPermission(() => taxiLocationController.getCurrentLocation(_mapController)),
                  child: Icon(Icons.my_location, size: 35, color: Theme.of(context).primaryColor),
                ),
              ),
            ]),
          ),

          Positioned(bottom: 0, right: 0, left: 0,
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [BoxShadow(color: Theme.of(context).disabledColor.withValues(alpha: 0.2), blurRadius: 10)],
                color: Theme.of(context).cardColor,
              ),
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: SafeArea(
                child: taxiLocationController.isLoading ? Container(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                  child: LoadingAnimationWidget.waveDots(color: Colors.white, size: 40),
                ) : CustomButton(
                  buttonText: outOfZone ? 'service_not_available_in_this_area'.tr : 'pick_address'.tr,
                  // Closes the map and the search screen behind it, back to the booking card.
                  onPressed: outOfZone || _pickedAddress(taxiLocationController) == null ? null : () => Get.close(2),
                ),
              ),
            ),
          ),
        ]),
      );
    });
  }

  AddressModel? _pickedAddress(TaxiLocationController controller) => _isPickup ? controller.fromAddress : controller.toAddress;

  LatLng _startingPoint(TaxiLocationController controller) {
    final AddressModel? address = _pickedAddress(controller);
    final double? latitude = double.tryParse(address?.latitude ?? '');
    final double? longitude = double.tryParse(address?.longitude ?? '');
    if(latitude == null || longitude == null) return controller.initialPosition;
    return LatLng(latitude, longitude);
  }

  void _checkPermission(Function onTap) async {
    LocationPermission permission = await Geolocator.checkPermission();
    if(permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if(permission == LocationPermission.denied) {
      showCustomSnackBar('you_have_to_allow'.tr);
    } else if(permission == LocationPermission.deniedForever) {
      Get.dialog(const PermissionDialogWidget());
    } else {
      onTap();
    }
  }
}

// SUMMARY
// Rental map screen for confirming one address — the pickup or the destination, whichever is being
// set. Shows the map with the animated centre pin, the address search bar, zoom and my-location
// controls, and hands the picked address back to the booking card.
