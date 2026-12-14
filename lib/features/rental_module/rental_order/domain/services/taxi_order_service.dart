import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_model.dart';
import 'package:sixam_mart/features/rental_module/rental_order/domain/repositories/taxi_order_repository_interface.dart';
import 'package:sixam_mart/features/rental_module/rental_order/domain/services/taxi_order_service_interface.dart';

class TaxiOrderService implements TaxiOrderServiceInterface {
  final TaxiOrderRepositoryInterface taxiOrderRepositoryInterface;

  TaxiOrderService({required this.taxiOrderRepositoryInterface});

  @override
  Future<TripModel?> getTripList({required int offset, required String type}) async {
    return await taxiOrderRepositoryInterface.getTripList(offset: offset, type: type);
  }

  @override
  Future<TripDetailsModel?> getTripDetails({required int id, String? phone, bool handleError = true}) async {
    return await taxiOrderRepositoryInterface.getTripDetails(id: id, phone: phone, handleError: handleError);
  }

  @override
  Future<bool> cancelTrip({required int id, String? reason, String? note}) async {
    return await taxiOrderRepositoryInterface.cancelTrip(id: id, reason: reason, note: note);
  }

  @override
  Future<List<String>> getCancellationReasons() async {
    final Response response = await taxiOrderRepositoryInterface.getCancellationReasons();
    if(!ApiClient.isSuccessCode(response.statusCode)) {
      return [];
    }
    return ResponseParser.listOrEmpty(response.body)
        .map((dynamic item) => item is Map ? item['reason']?.toString().trim() ?? '' : '')
        .where((String reason) => reason.isNotEmpty).toList();
  }

  @override
  Future<bool> deleteTrip({required int id}) async {
    return await taxiOrderRepositoryInterface.deleteTrip(id: id);
  }

  @override
  Future<Response> makeTripPayment({required int id, required String paymentMethod, String? paymentGateWayName, String? paymentFor}) async {
    return await taxiOrderRepositoryInterface.makeTripPayment(id: id, paymentMethod: paymentMethod, paymentGateWayName: paymentGateWayName, paymentFor: paymentFor);
  }

  @override
  Future<Response> claimDeposit({required int tripId, required String method, int? offlineMethodId, Map<String, String>? offlineInfo}) async {
    return await taxiOrderRepositoryInterface.claimDeposit(tripId: tripId, method: method, offlineMethodId: offlineMethodId, offlineInfo: offlineInfo);
  }

  @override
  Future<bool> addVehicleReview({required int tripId, required int vehicleId, required int vehicleIdentityId, required int rating, required String comment}) async {
    return await taxiOrderRepositoryInterface.addVehicleReview(tripId: tripId, vehicleId: vehicleId, vehicleIdentityId: vehicleIdentityId, rating: rating, comment: comment);
  }


}

// SUMMARY
// Rental trip business logic: passes trip reads and actions through to the repository, and turns the cancellation
// reasons the API sends into the plain list of texts the cancel sheet offers.
