
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_model.dart';
import 'package:sixam_mart/features/rental_module/rental_order/domain/repositories/taxi_order_repository_interface.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';

class TaxiOrderRepository implements TaxiOrderRepositoryInterface {
  final ApiClient apiClient;

  TaxiOrderRepository({required this.apiClient});

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) async {
    return await cancelTrip(id: id!);
  }

  @override
  Future<bool> cancelTrip({required int id, String? reason, String? note}) async {
    final Map<String, String> body = {'_method': 'put'};
    if(reason != null) {
      body['cancellation_reason'] = reason;
    }
    if(note != null && note.isNotEmpty) {
      body['cancellation_note'] = note;
    }
    Response response = await apiClient.putData('${AppConstants.tripCancelUri}?trip_id=$id${!AuthHelper.isLoggedIn() ? '&guest_id=${AuthHelper.getGuestId()}' : ''}', body);
    return response.statusCode == 200;
  }

  @override
  Future<Response> getCancellationReasons() async {
    return await apiClient.getData('${AppConstants.tripCancellationReasonUri}?limit=50&offset=1', handleError: false);
  }

  @override
  Future<bool> deleteTrip({required int id}) async {
    Response response = await apiClient.deleteData('${AppConstants.tripDeleteUri}?trip_id=$id${!AuthHelper.isLoggedIn() ? '&guest_id=${AuthHelper.getGuestId()}' : ''}');
    return response.statusCode == 200;
  }

  @override
  Future get(String? id) {
    throw UnimplementedError();
  }

  @override
  Future<TripModel?> getTripList({required int offset, required String type}) async {
    TripModel? tripModel;

    Response response = await apiClient.getData('${AppConstants.tripListUri}/$type?offset=$offset&limit=10');
    if (response.statusCode == 200) {
      tripModel = TripModel.fromJson(response.body);
    }
    return tripModel;
  }

  @override
  Future<TripDetailsModel?> getTripDetails({required int id, String? phone, bool handleError = true}) async {
    TripDetailsModel? tripDetailsModel;

    Response response = await apiClient.getData('${AppConstants.tripDetailsUri}?trip_id=$id${!AuthHelper.isLoggedIn() ? '&guest_id=${AuthHelper.getGuestId()}${phone != null ? '&contact_number=$phone' : ''}' : ''}', handleError: handleError);
    if (response.statusCode == 200) {
      tripDetailsModel = TripDetailsModel.fromJson(response.body);
    }
    return tripDetailsModel;
  }

  @override
  Future<Response> makeTripPayment({required int id, required String paymentMethod, String? paymentGateWayName, String? paymentFor}) async {
    Map<String, dynamic> body = {};
    if(paymentGateWayName == null) {
      body.addAll({"trip_id": id, "payment_method": paymentMethod});
    }else {
      body.addAll({
        "trip_id": id,
        "payment_method": paymentMethod,
        "payment_gateway": paymentGateWayName,
        "callback_url": AppConstants.baseUrl,
        "payment_platform": 'app'
      });
    }
    // Only the deposit names what is being paid; the endpoint settles the fare when nothing is sent.
    if(paymentFor != null) {
      body['payment_for'] = paymentFor;
    }
    return await apiClient.postData('${AppConstants.tripPaymentUri}${!AuthHelper.isLoggedIn() ? '?guest_id=${AuthHelper.getGuestId()}' : ''}', body);
  }

  @override
  Future<Response> claimDeposit({required int tripId, required String method, int? offlineMethodId, Map<String, String>? offlineInfo}) async {
    final Map<String, dynamic> body = <String, dynamic>{"trip_id": tripId, "method": method};
    if(offlineMethodId != null) {
      body['offline_method_id'] = offlineMethodId;
      body['offline_info'] = offlineInfo ?? <String, String>{};
    }
    return await apiClient.postData(AppConstants.tripDepositClaimUri, body);
  }

  @override
  Future getList({int? offset}) {
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int? id) {
    throw UnimplementedError();
  }

  @override
  Future<bool> addVehicleReview({required int tripId, required int vehicleId, required int vehicleIdentityId, required int rating, required String comment}) async {
    Map<String, dynamic> data = {
      "trip_id": tripId,
      "vehicle_id": vehicleId,
      "vehicle_identity_id": vehicleIdentityId,
      "rating": rating,
      "comment": comment,
    };
    Response response = await apiClient.postData('${AppConstants.addTaxiReviewUri}${!AuthHelper.isLoggedIn() ? '?guest_id=${AuthHelper.getGuestId()}' : ''}', data);
    return ApiClient.isSuccessCode(response.statusCode);
  }
  
}

// SUMMARY
// Reads and changes a customer's rental trips over the API: the trip list and details, cancelling a pending trip
// with the reason and note the platform asks for, its cancellation reasons, payments, deposit claims and reviews.
