import 'package:sixam_mart/features/service_module/request_service/domain/models/requested_service_model.dart';
import 'package:sixam_mart/features/service_module/request_service/domain/repositories/requested_service_repository_interface.dart';
import 'package:sixam_mart/features/service_module/request_service/domain/services/requested_service_service_interface.dart';

class RequestedServiceService implements RequestedServiceServiceInterface {
  final RequestedServiceRepositoryInterface requestedServiceRepositoryInterface;
  RequestedServiceService({required this.requestedServiceRepositoryInterface});

  @override
  Future<RequestedServiceListResult?> getRequestedServices(int offset) async {
    final Map<String, dynamic>? body = await requestedServiceRepositoryInterface.getRequestedServices(offset);
    return body == null ? null : RequestedServiceListResult.fromJson(body);
  }
}

// SUMMARY
// Turns the raw requested-services response into typed models for the controller.
