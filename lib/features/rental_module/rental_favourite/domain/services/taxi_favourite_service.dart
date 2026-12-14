import 'package:get/get_connect/http/src/response/response.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_favourite/domain/repositories/taxi_favourite_repository_interface.dart';
import 'package:sixam_mart/features/rental_module/rental_favourite/domain/services/taxi_favourite_service_interface.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';

class TaxiFavouriteService implements TaxiFavouriteServiceInterface {
  final TaxiFavouriteRepositoryInterface taxiFavouriteRepositoryInterface;
  TaxiFavouriteService({required this.taxiFavouriteRepositoryInterface});

  @override
  Future<ResponseModel> addVehicleFavouriteList(int id, bool isProvider) async{
    return await taxiFavouriteRepositoryInterface.addVehicleFavouriteList(id, isProvider);
  }

  @override
  Future<ResponseModel> removeVehicleFavouriteList(int? id, bool isProvider) async{
    return await taxiFavouriteRepositoryInterface.delete(id, isProvider: isProvider);
  }

  @override
  Future<Response> getFavouriteTaxiList() async {
    return await taxiFavouriteRepositoryInterface.getList();
  }

  @override
  List<int?> wishProviderIdList(store) {
    List<int?> wishStoreIdList = [];
    wishStoreIdList.add(TaxiVendorModel.fromJson(store).id);

    return wishStoreIdList;
  }

  @override
  List<int?> wishVehicleIdList(VehicleModel vehicle) {
    List<int?> wishVehicleIdList = [];
    wishVehicleIdList.add(vehicle.id);

    return wishVehicleIdList;
  }

  @override
  List<VehicleModel?> wishVehicleList(VehicleModel vehicle) {
    List<VehicleModel?> wishVehicleList = [];
    wishVehicleList.add(vehicle);

    return wishVehicleList;
  }
}