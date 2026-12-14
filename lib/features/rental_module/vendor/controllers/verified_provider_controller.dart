import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/last_trip_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/services/taxi_home_service_interface.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/verified_provider_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/services/verified_provider_service_interface.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/domain/services/taxi_order_service_interface.dart';
import 'package:sixam_mart/features/rental_module/vehicle_details_screen/rental_vehicle_details_screen.dart';

class VerifiedProviderController extends GetxController implements GetxService {
  final VerifiedProviderServiceInterface verifiedProviderServiceInterface;

  VerifiedProviderController({required this.verifiedProviderServiceInterface});

  VerifiedProviderResponse? _verifiedProviderResponse;
  VerifiedProviderResponse? get verifiedProviderResponse => _verifiedProviderResponse;

  List<LastTripModel>? _lastTrips;
  List<LastTripModel>? get lastTrips => _lastTrips;

  int? _rebookingTripId;
  int? get rebookingTripId => _rebookingTripId;

  Future<void> getVerifiedProviders(int offset, {bool reload = false, bool notify = true, int limit = 10}) async {
    if (reload || offset == 1) {
      _verifiedProviderResponse = null;
      if (notify) update();
    }
    final VerifiedProviderResponse? response = await verifiedProviderServiceInterface.getVerifiedProviders(
      offset: offset, limit: limit,
    );
    if (response != null) {
      if (offset == 1 || _verifiedProviderResponse == null) {
        _verifiedProviderResponse = response;
      } else {
        _verifiedProviderResponse!.totalSize = response.totalSize;
        _verifiedProviderResponse!.offset = response.offset;
        _verifiedProviderResponse!.stores!.addAll(response.stores ?? []);
      }
    }
    update();
  }

  Future<void> getLastTrips({bool reload = false, bool notify = true}) async {
    if (reload) {
      _lastTrips = null;
      if (notify) update();
    }
    final List<LastTripModel> response = await verifiedProviderServiceInterface.getLastTrips();
    _lastTrips = response;
    update();
  }

  // The booked trip is set up again on its vehicle, so the customer reviews and changes it before checkout.
  Future<void> rebookTrip(LastTripModel lastTrip) async {
    _rebookingTripId = lastTrip.id;
    update();
    try {
      final TripDetailsModel? trip = await Get.find<TaxiOrderServiceInterface>().getTripDetails(id: lastTrip.id);

      // Checkout carries one vehicle, so a trip that had several is rebooked with its first.
      final TripDetails? line = trip?.tripDetails?.firstOrNull;
      final int? vehicleId = line?.vehicleDetails?.id ?? lastTrip.tripDetails.firstOrNull?.vehicleId;
      if(trip == null || vehicleId == null || vehicleId <= 0) {
        showCustomSnackBar('failed_to_reorder_trip'.tr);
        return;
      }

      // Asked fresh, as the provider may have suspended or removed the vehicle since the trip. A failure is the
      // unavailable message below, so the server's own error stays silent.
      final VehicleModel? vehicle = await Get.find<TaxiHomeServiceInterface>().getVehicleDetails(id: vehicleId, handleError: false);
      if(vehicle == null || vehicle.status != 1 || vehicle.adminSuspended == 1) {
        showCustomSnackBar('vehicle_currently_unavailable'.tr);
        return;
      }

      Get.find<TaxiLocationController>().prefillFromTrip(trip);
      Get.to(() => RentalVehicleDetailsScreen(
        vehicleId: vehicleId, fromSelectVehicleScreen: true, openTripInfo: true, initialQuantity: line?.quantity ?? 1,
      ), transition: Transition.cupertino);
    } finally {
      _rebookingTripId = null;
      update();
    }
  }
}

// SUMMARY
// Holds the rental home's verified providers and the customer's last trips, and rebooks a
// last trip by setting it up again and opening its vehicle with the trip info sheet. A vehicle that is no
// longer available is reported instead of opened.
