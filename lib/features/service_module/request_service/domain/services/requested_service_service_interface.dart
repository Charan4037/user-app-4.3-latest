import 'package:sixam_mart/features/service_module/request_service/domain/models/requested_service_model.dart';

abstract class RequestedServiceServiceInterface {
  Future<RequestedServiceListResult?> getRequestedServices(int offset);
}

// SUMMARY
// Contract for loading the customer's requested services as typed models.
