import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_model.dart';
import 'package:sixam_mart/interfaces/repository_interface.dart';

abstract class TaxiOrderRepositoryInterface extends RepositoryInterface {
  Future<TripModel?> getTripList({required int offset, required String type});
  Future<TripDetailsModel?> getTripDetails({required int id, String? phone, bool handleError = true});
  Future<bool> cancelTrip({required int id, String? reason, String? note});
  Future<Response> getCancellationReasons();
  Future<bool> deleteTrip({required int id});
  Future<Response> makeTripPayment({required int id, required String paymentMethod, String? paymentGateWayName, String? paymentFor});
  Future<Response> claimDeposit({required int tripId, required String method, int? offlineMethodId, Map<String, String>? offlineInfo});
  Future<bool> addVehicleReview({required int tripId, required int vehicleId, required int vehicleIdentityId, required int rating, required String comment});
}

// SUMMARY
// Contract for reading and changing a customer's rental trips, including cancelling one with a reason.
