abstract class RequestedServiceRepositoryInterface {
  Future<Map<String, dynamic>?> getRequestedServices(int offset);
}

// SUMMARY
// Contract for fetching the signed-in customer's requested services, one page at a time, as raw response data.
