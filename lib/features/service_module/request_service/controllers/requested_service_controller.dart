import 'package:get/get.dart';
import 'package:sixam_mart/features/category/domain/services/category_service_interface.dart';
import 'package:sixam_mart/features/service_module/request_service/domain/models/requested_service_model.dart';
import 'package:sixam_mart/features/service_module/request_service/domain/services/requested_service_service_interface.dart';

class RequestedServiceController extends GetxController implements GetxService {
  final CategoryServiceInterface categoryServiceInterface;
  final RequestedServiceServiceInterface requestedServiceServiceInterface;

  RequestedServiceController({required this.categoryServiceInterface, required this.requestedServiceServiceInterface});

  List<RequestedServiceModel>? _requestedServices;
  List<RequestedServiceModel>? get requestedServices => _requestedServices;

  int _totalSize = 0;
  int _offset = 1;
  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => (_requestedServices?.length ?? 0) < _totalSize;

  Future<void> getRequestedServices() async {
    _offset = 1;
    _requestedServices = null;
    update();
    final RequestedServiceListResult? result = await requestedServiceServiceInterface.getRequestedServices(_offset);
    _requestedServices = result?.items ?? [];
    _totalSize = result?.totalSize ?? 0;
    update();
  }

  Future<void> loadMore() async {
    if(_isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    update();
    final RequestedServiceListResult? result = await requestedServiceServiceInterface.getRequestedServices(_offset + 1);
    if(result != null) {
      _offset++;
      _requestedServices!.addAll(result.items);
      _totalSize = result.totalSize;
    }
    _isLoadingMore = false;
    update();
  }
}

// SUMMARY
// Holds the customer's requested services in memory, loading the first page and further pages as they scroll.
