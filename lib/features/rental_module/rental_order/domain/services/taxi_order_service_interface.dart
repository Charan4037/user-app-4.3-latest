import 'package:get/get_connect/connect.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_model.dart';

abstract class TaxiOrderServiceInterface {
  Future<TripModel?> getTripList({required int offset, required String type});
  Future<TripDetailsModel?> getTripDetails({required int id, String? phone, bool handleError = true});
  Future<bool> cancelTrip({required int id, String? reason, String? note});
  Future<List<String>> getCancellationReasons();
  Future<bool> deleteTrip({required int id});
  Future<Response> makeTripPayment({required int id, required String paymentMethod, String? paymentGateWayName, String? paymentFor});
  Future<Response> claimDeposit({required int tripId, required String method, int? offlineMethodId, Map<String, String>? offlineInfo});
  Future<bool> addVehicleReview({required int tripId, required int vehicleId, required int vehicleIdentityId, required int rating, required String comment});
}

// SUMMARY
// Contract for the rental trip service, including the cancellation reasons and cancelling with a reason and note.
