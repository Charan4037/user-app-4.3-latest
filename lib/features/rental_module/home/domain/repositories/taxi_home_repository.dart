import 'dart:convert';
import 'package:get/get_connect/http/src/response/response.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/api/local_client.dart';
import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/features/rental_module/common/models/taxi_brand_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/popular_car_suggestion_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/selected_cars_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/taxi_banner_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/taxi_coupon_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/top_rated_cars_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_category_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/repositories/taxi_home_repository_interface.dart';
import 'package:sixam_mart/util/app_constants.dart';

class TaxiHomeRepository implements TaxiHomeRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  TaxiHomeRepository({required this.sharedPreferences, required this.apiClient});

  @override
  Future<TopRatedCarsModel?> getTopRatedCarList(int offset, {required DataSourceEnum source}) async {
    TopRatedCarsModel? carsModel;
    String cacheId = '${AppConstants.getTopRatedCarsUri}?offset=$offset&limit=10';

    switch(source) {
      case DataSourceEnum.client:
        Response response = await apiClient.getData('${AppConstants.getTopRatedCarsUri}?offset=$offset&limit=10');
        if (response.statusCode == 200) {

          carsModel = TopRatedCarsModel.fromJson(response.body);
          LocalClient.organize(DataSourceEnum.client, cacheId, response.bodyString ?? '', apiClient.getHeader());
        }

      case DataSourceEnum.local:

        String? cacheResponseData = await LocalClient.organize(DataSourceEnum.local, cacheId, null, null);
        if(cacheResponseData != null) {
          carsModel = TopRatedCarsModel.fromJson(ResponseParser.payloadOf(jsonDecode(cacheResponseData)));
        }

    }
    return carsModel;
  }

  @override
  Future<TaxiBannerModel?> getTaxiBannerList({DataSourceEnum source = DataSourceEnum.local}) async {
    TaxiBannerModel? taxiBannerModel;
    String cacheId = AppConstants.getTaxiBannerUri;

    switch(source) {
      case DataSourceEnum.client:
        Response response = await apiClient.getData(AppConstants.getTaxiBannerUri);
        if (response.statusCode == 200) {

          taxiBannerModel = TaxiBannerModel.fromJson(response.body);
          LocalClient.organize(DataSourceEnum.client, cacheId, response.bodyString ?? '', apiClient.getHeader());
        }

      case DataSourceEnum.local:

        String? cacheResponseData = await LocalClient.organize(DataSourceEnum.local, cacheId, null, null);
        if(cacheResponseData != null) {
          taxiBannerModel = TaxiBannerModel.fromJson(ResponseParser.payloadOf(jsonDecode(cacheResponseData)));
        }

    }
    return taxiBannerModel;
  }

  @override
  Future<List<TaxiCouponModel>?> getTaxiCouponList({int? customerId, int? providerId, DataSourceEnum source = DataSourceEnum.local}) async {
    List<TaxiCouponModel>? coupons;
    String cacheId = AppConstants.getTaxiCouponUri;

    // Build the query string from the optional params so customer_id and
    // provider_id can be sent independently or together.
    final List<String> queryParams = [];
    if (customerId != null) queryParams.add('customer_id=$customerId');
    if (providerId != null) queryParams.add('provider_id=$providerId');
    final String query = queryParams.isEmpty ? '' : '?${queryParams.join('&')}';

    switch(source) {
      case DataSourceEnum.client:
        Response response = await apiClient.getData('${AppConstants.getTaxiCouponUri}$query');
        if (response.statusCode == 200) {
          final List<dynamic> couponsJson = ResponseParser.listOrEmpty(response.body);
          coupons = [];
          for (final dynamic v in couponsJson) { coupons.add(TaxiCouponModel.fromJson(v)); }
          LocalClient.organize(DataSourceEnum.client, cacheId, jsonEncode(couponsJson), apiClient.getHeader());
        }

      case DataSourceEnum.local:

        String? cacheResponseData = await LocalClient.organize(DataSourceEnum.local, cacheId, null, null);
        if(cacheResponseData != null) {
          coupons = [];
          jsonDecode(cacheResponseData).forEach((v) {
            coupons!.add(TaxiCouponModel.fromJson(v));
          });
        }

    }
    return coupons;
  }

  @override
  Future<VehicleModel?> getVehicleDetails({required int id, bool handleError = true}) async {
    VehicleModel? vehicleDetailsModel;

    Response response = await apiClient.getData('${AppConstants.getVehicleDetailsUri}/$id', handleError: handleError);
    if (response.statusCode == 200) {
      vehicleDetailsModel = VehicleModel.fromJson(response.body);
    }
    return vehicleDetailsModel;
  }

  @override
  Future<SelectedCarsModel?> getSelectedCars({required int offset, String? name,
    double? minPrice, double? maxPrice, List<int>? brandIds, List<String>? seatingCapacity,
    bool? airCondition, bool? nonAirCondition, List<int>? categoryIds,
    required LatLng pickupLocation, String? drivenBy, String? tripType, String? date, int? rating,
    String? sortBy, List<String>? transmissionTypes}) async {

    SelectedCarsModel? selectedCarsModel;
    final Map<String, String> query = <String, String>{
      'offset': '$offset',
      'limit': '10',
      // Quoted coordinates handed the server text where it reads a point, so they go as numbers.
      'pickup_location': jsonEncode(<String, double>{
        'lat': pickupLocation.latitude,
        'lng': pickupLocation.longitude,
      }),
    };
    if (categoryIds != null && categoryIds.isNotEmpty) query['category_ids'] = '$categoryIds';
    if (name != null && name.isNotEmpty) query['name'] = name;
    if (minPrice != null && minPrice > 0) query['min_price'] = '$minPrice';
    if (maxPrice != null && maxPrice > 0) query['max_price'] = '$maxPrice';
    if (brandIds != null && brandIds.isNotEmpty) query['brand_ids'] = '$brandIds';
    if (seatingCapacity != null && seatingCapacity.isNotEmpty) query['seating_capacity'] = '$seatingCapacity';
    if (airCondition ?? false) query['air_condition'] = 'true';
    if (nonAirCondition ?? false) query['no_air_condition'] = 'true';
    // Browsing a category asks for any flow; only a search made from the booking card names one.
    query['driven_by'] = drivenBy ?? 'any';
    if (tripType != null) query['trip_type'] = tripType;
    // Sending the pickup time also drops providers that are closed then, so it goes only with a trip.
    if (date != null) query['date'] = date;
    if (rating != null && rating > 0) query['rating'] = '$rating';
    if (sortBy != null && sortBy.isNotEmpty) query['sortby_price'] = sortBy;
    if (transmissionTypes != null && transmissionTypes.isNotEmpty) query['transmission_type'] = jsonEncode(transmissionTypes);

    // Uri's own query builder is form encoded, which writes the space in a date as '+' and leaves
    // the server reading '2026-10-19+10:39:02'. Percent encoding each value keeps it a space.
    final String queryString = query.entries
        .map((MapEntry<String, String> entry) => '${entry.key}=${Uri.encodeComponent(entry.value)}')
        .join('&');

    Response response = await apiClient.getData('${AppConstants.getSelectVehiclesUri}?$queryString');
    if (response.statusCode == 200) {
      selectedCarsModel = SelectedCarsModel.fromJson(response.body);
    }
    return selectedCarsModel;
  }

  @override
  Future<List<String>?> getSearchSuggestions({required String? name}) async {
    List<String>? vehicles;

    Response response = await apiClient.getData('${AppConstants.getSearchVehicleSuggestionUri}?name=$name');
    if (response.statusCode == 200) {
      vehicles = [];
      for (final dynamic v in ResponseParser.listOrEmpty(response.body)) {
        vehicles.add(v as String);
      }
    }

    return vehicles;
  }

  @override
  Future<VehicleCategoryModel?> getVehicleCategories({required int offset}) async {
    VehicleCategoryModel? vehicleCategoryModel;

    Response response = await apiClient.getData('${AppConstants.getVehicleCategoriesUri}?offset=$offset&limit=25');
    if (response.statusCode == 200) {
      vehicleCategoryModel = VehicleCategoryModel.fromJson(response.body);
    }
    return vehicleCategoryModel;
  }

  @override
  Future<TaxiBrandModel?> getTaxiBrandList(int offset) async {
    TaxiBrandModel? taxiBrandModel;

    Response response = await apiClient.getData('${AppConstants.getTaxiBrandListUri}?offset=$offset&limit=10');
    if (response.statusCode == 200) {
      taxiBrandModel = TaxiBrandModel.fromJson(response.body);
    }
    return taxiBrandModel;
  }

  @override
  Future<List<PopularCarSuggestionModel>?> getPopularSearchList() async {
    List<PopularCarSuggestionModel>? popularCarSearchModel;

    Response response = await apiClient.getData(AppConstants.getPopularTaxiSuggestionUri);
    if (response.statusCode == 200) {
      popularCarSearchModel = [];
      for (final dynamic vehicle in ResponseParser.listOrEmpty(response.body)) {
        popularCarSearchModel.add(PopularCarSuggestionModel.fromJson(vehicle));
      }
    }
    return popularCarSearchModel;
  }

  @override
  Future<bool> saveSearchHistory(List<String> searchHistories) async {
    return await sharedPreferences.setStringList(AppConstants.taxiSearchHistory, searchHistories);
  }

  @override
  List<String> getSearchHistory() {
    return sharedPreferences.getStringList(AppConstants.taxiSearchHistory) ?? [];
  }

  @override
  Future<bool> clearSearchHistory() async {
    return sharedPreferences.setStringList(AppConstants.taxiSearchHistory, []);
  }

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) {
    throw UnimplementedError();
  }

  @override
  Future get(String? id) {
    throw UnimplementedError();
  }

  @override
  Future getList({int? offset}) {
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int? id) {
    throw UnimplementedError();
  }

  
}