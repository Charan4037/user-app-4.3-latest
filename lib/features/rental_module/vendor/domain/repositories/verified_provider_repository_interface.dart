import 'package:sixam_mart/features/rental_module/home/domain/models/last_trip_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/verified_provider_model.dart';
import 'package:sixam_mart/interfaces/repository_interface.dart';

abstract class VerifiedProviderRepositoryInterface implements RepositoryInterface {
  Future<VerifiedProviderResponse?> getVerifiedProviders({required int offset, int limit = 10});
  Future<List<LastTripModel>> getLastTrips();
}
