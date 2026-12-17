import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/service_module/request_service/domain/repositories/requested_service_repository_interface.dart';
import 'package:sixam_mart/util/app_constants.dart';

class RequestedServiceRepository implements RequestedServiceRepositoryInterface {
  final ApiClient apiClient;
  RequestedServiceRepository({required this.apiClient});

  @override
  Future<Map<String, dynamic>?> getRequestedServices(int offset) async {
    final Response response = await apiClient.getData('${AppConstants.requestedServicesUri}?limit=20&offset=$offset');
    if(ApiClient.isSuccessCode(response.statusCode) && response.body is Map<String, dynamic>) {
      return response.body as Map<String, dynamic>;
    }
    return null;
  }
}

// SUMMARY
// Loads one page of the customer's requested services from the service module API and hands back the raw response body.
