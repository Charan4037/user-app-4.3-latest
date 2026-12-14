import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_favourite/domain/services/taxi_favourite_service_interface.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';

class TaxiFavouriteController extends GetxController implements GetxService {
  final TaxiFavouriteServiceInterface taxiFavouriteServiceInterface;

  TaxiFavouriteController({required this.taxiFavouriteServiceInterface});

  List<VehicleModel?>? _wishVehicleList;
  List<VehicleModel?>? get wishVehicleList => _wishVehicleList;

  List<int?> _wishVehicleIdList = [];
  List<int?> get wishVehicleIdList => _wishVehicleIdList;

  List<TaxiVendorModel?>? _wishProviderList;
  List<TaxiVendorModel?>? get wishProviderList => _wishProviderList;

  List<int?> _wishProviderIdList = [];
  List<int?> get wishProviderIdList => _wishProviderIdList;

  bool _isRemoving = false;
  // A heart tapped again while its request is still out would send a second one that can reach the server first.
  final Set<String> _requestsOut = <String>{};
  bool get isRemoving => _isRemoving;

  void addToFavouriteList({required VehicleModel? vehicle, required int? providerId, required bool isProvider, bool getXSnackBar = false}) async {
    final int? id = isProvider ? providerId : vehicle!.id;
    final String request = '$isProvider$id';
    if(!_requestsOut.add(request)) {
      return;
    }
    _isRemoving = true;
    if(isProvider) {
      _wishProviderIdList.add(id);
    }else{
      _wishVehicleIdList.add(id);
      (_wishVehicleList ??= []).add(vehicle);
    }
    update();

    ResponseModel responseModel = await taxiFavouriteServiceInterface.addVehicleFavouriteList(id!, isProvider);
    if (responseModel.isSuccess) {
      showCustomSnackBar(responseModel.message, isError: false, getXSnackBar: getXSnackBar);
      // A provider is only known by its id here, so the list is read again to get its card.
      if(isProvider) {
        await getFavouriteTaxiList();
      }
    } else {
      if(isProvider) {
        _wishProviderIdList.remove(id);
      }else{
        _wishVehicleIdList.remove(id);
        _wishVehicleList?.removeWhere((wished) => wished?.id == id);
      }
      showCustomSnackBar(responseModel.message, isError: true, getXSnackBar: getXSnackBar);
    }
    _requestsOut.remove(request);
    _isRemoving = false;
    update();
  }

  void removeFromFavouriteList(int? id, bool isProvider, {bool getXSnackBar = false}) async {
    final String request = '$isProvider$id';
    if(!_requestsOut.add(request)) {
      return;
    }
    _isRemoving = true;

    VehicleModel? vehicle;
    TaxiVendorModel? provider;
    if(isProvider) {
      _wishProviderIdList.remove(id);
      final int index = _wishProviderList?.indexWhere((wished) => wished?.id == id) ?? -1;
      provider = index == -1 ? null : _wishProviderList!.removeAt(index);
    }else {
      _wishVehicleIdList.remove(id);
      final int index = _wishVehicleList?.indexWhere((wished) => wished?.id == id) ?? -1;
      vehicle = index == -1 ? null : _wishVehicleList!.removeAt(index);
    }
    update();

    ResponseModel responseModel = await taxiFavouriteServiceInterface.removeVehicleFavouriteList(id, isProvider);
    if (responseModel.isSuccess) {
      showCustomSnackBar(responseModel.message, isError: false, getXSnackBar: getXSnackBar);
    }
    else {
      showCustomSnackBar(responseModel.message, isError: true, getXSnackBar: getXSnackBar);
      if(isProvider) {
        _wishProviderIdList.add(id);
        if(provider != null) {
          _wishProviderList!.add(provider);
        }
      }else {
        _wishVehicleIdList.add(id);
        if(vehicle != null) {
          _wishVehicleList!.add(vehicle);
        }
      }
    }
    _requestsOut.remove(request);
    _isRemoving = false;
    update();
  }

  Future<void> getFavouriteTaxiList() async {
    Response response = await taxiFavouriteServiceInterface.getFavouriteTaxiList();

    if (response.statusCode == 200) {
      _wishVehicleList = [];
      _wishProviderList = [];
      _wishProviderIdList = [];
      _wishVehicleIdList = [];

      // Two lists in one body, so read each by name — a `data` fallback would
      // hand both loops the same list.
      for (final dynamic vehicles in ResponseParser.namedListOf(response.body, 'vehicles')) {
        VehicleModel? vehicle;
        try{
          vehicle = VehicleModel.fromJson(vehicles);
        }catch(e){
          debugPrint('exception create in Vehicle list create : $e');
        }
        if(vehicle != null) {
          _wishVehicleList!.add(vehicle);
          _wishVehicleIdList.add(vehicle.id);
        }
      }

      // `providers` was previously read unguarded — a body without it threw here.
      for (final dynamic providers in ResponseParser.namedListOf(response.body, 'providers')) {
        TaxiVendorModel? provider;
        try{
          provider = TaxiVendorModel.fromJson(providers);
        }catch(e){
          debugPrint('exception create in Provider list create : $e');
        }
        if(provider != null) {
          _wishProviderList!.add(provider);
          _wishProviderIdList.add(provider.id);
        }
      }
    }
    update();
  }

  void removeFavourite() {
    _wishVehicleIdList = [];
    _wishProviderIdList = [];
  }

}

// SUMMARY
// Holds the customer's favourite rental vehicles and providers, and which of them are hearted. Adds and removes
// update the lists straight away and put them back if the server refuses.
