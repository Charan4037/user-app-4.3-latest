import 'package:get/get.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_provider_review_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/taxi_vendor_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/vendor_banner_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/vendor_vehicle_category_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/vendor_vehicles_model.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/services/taxi_vendor_service_interface.dart';
import 'package:sixam_mart/helper/date_converter.dart';

class TaxiVendorController extends GetxController implements GetxService {
  final TaxiVendorServiceInterface taxiVendorServiceInterface;

  TaxiVendorController({required this.taxiVendorServiceInterface});

  TaxiVendorModel? _taxiVendor;
  TaxiVendorModel? get taxiVendor => _taxiVendor;

  VendorVehiclesModel? _taxiVendorVehicleList;
  VendorVehiclesModel? get taxiVendorVehicleList => _taxiVendorVehicleList;

  List<VehiclesCategory>? _categories;
  List<VehiclesCategory>? get categories => _categories;

  int? _categoryId;
  int? get categoryId => _categoryId;

  double _minPrice = 0;
  double get minPrice => _minPrice;

  double _maxPrice = 0;
  double get maxPrice => _maxPrice;

  List<String> _selectedSeatingCapacity = [];
  List<String> get selectedSeatingCapacity => _selectedSeatingCapacity;

  List<int> _selectedBrands = [];
  List<int> get selectedBrands => _selectedBrands;

  bool _airCondition = false;
  bool get airCondition => _airCondition;

  bool _nonAirCondition = false;
  bool get nonAirCondition => _nonAirCondition;

  double _priceCeiling = 0;
  double get priceCeiling => _priceCeiling;

  _FilterSnapshot? _editSnapshot;

  bool _isFilterActive = false;
  bool get isFilterActive => _isFilterActive;

  TaxiProviderReviewModel? _providerReviewDetails;
  TaxiProviderReviewModel? get providerReviewDetails => _providerReviewDetails;

  List<Reviews>? _providerReviewList;
  List<Reviews>? get providerReviewList => _providerReviewList;

  List<VendorBannerModel>? _vendorBannerList;
  List<VendorBannerModel>? get vendorBannerList => _vendorBannerList;

  void setCategoryId(int? id, {bool canUpdate = true}) {
    _categoryId = id;
    if(canUpdate) {
      update();
    }
  }

  Future<void> getTaxiVendorDetails(int vendorId) async {
    _taxiVendor = null;
    _taxiVendor = await taxiVendorServiceInterface.getTaxiVendorDetails(id: vendorId);
    update();
  }

  Future<void> getVendorBannerList(int id) async {
    _vendorBannerList = null;
    _vendorBannerList = await taxiVendorServiceInterface.getVendorBannerList(id: id);
    update();
  }

  Future<void> getVendorVehicleList({required int offset, required int vendorId, int? categoryId, String? searchName, bool canUpdate = true, bool fromFilter = false}) async {
    // Only a fresh page-one load clears the list; paginating must keep the rows already shown.
    if(offset == 1) {
      _taxiVendorVehicleList = null;
      if(canUpdate) {
        update();
      }
    }
    // The price range only narrows the request once the customer has applied a filter.
    final bool filtering = fromFilter || _isFilterActive;
    VendorVehiclesModel? vendorVehiclesModel = await taxiVendorServiceInterface.getVendorVehicleList(
      offset: offset, providerId: vendorId, categoryId: _categoryId, searchName:searchName,
      minPrice: filtering ? _minPrice : null, maxPrice: filtering ? _maxPrice : null,
      brandIds: _selectedBrands, seatingCapacity: _selectedSeatingCapacity,
      airCondition: _airCondition, nonAirCondition: _nonAirCondition,
    );
    if (vendorVehiclesModel != null) {
      if (offset == 1 || _taxiVendorVehicleList == null) {
        _taxiVendorVehicleList = vendorVehiclesModel;
        // The slider's upper bound is the provider's dearest vehicle, never a filtered subset's.
        final double listMax = vendorVehiclesModel.maxPrice ?? 0;
        if(listMax > _priceCeiling) {
          _priceCeiling = listMax;
        }
      } else {
        _taxiVendorVehicleList!.totalSize = vendorVehiclesModel.totalSize;
        _taxiVendorVehicleList!.offset = vendorVehiclesModel.offset;
        _taxiVendorVehicleList!.vehicles!.addAll(vendorVehiclesModel.vehicles!);
      }
      if(fromFilter) {
        _isFilterActive = true;
      } else if(!_isFilterActive) {
        _maxPrice = _priceCeiling;
      }
    } else if(offset == 1) {
      _taxiVendorVehicleList = VendorVehiclesModel(vehicles: [], totalSize: 0, offset: 1);
    }
    update();
  }

  Future<void> getVendorVehicleCategoryList() async {
    VendorVehicleCategoryModel? vendorVehicleCategoryModel = await taxiVendorServiceInterface.getVendorVehicleCategoryList();
    if(vendorVehicleCategoryModel != null) {
      _categories = [];
      _categories!.add(VehiclesCategory(id: -1, name: 'all'.tr));
      _categories!.addAll(vendorVehicleCategoryModel.vehicles!);
    }
    update();
  }


  /// Called when the filter sheet opens, so edits that are never applied can be thrown away.
  void beginFilterEdit() {
    _editSnapshot = _FilterSnapshot.of(this);
  }

  /// Called when the filter sheet closes without applying.
  void discardFilterEdit() {
    final _FilterSnapshot? snapshot = _editSnapshot;
    _editSnapshot = null;
    if(snapshot != null) {
      snapshot.restore(this);
    }
  }

  /// Called when the filter sheet applies its edits, so closing it no longer reverts them.
  void commitFilterEdit() {
    _editSnapshot = null;
  }

  void initFilterSetup({bool willUpdate = true, bool resetCeiling = false}) {
    if(resetCeiling) {
      _priceCeiling = 0;
    }
    _minPrice = 0;
    _maxPrice = _priceCeiling;
    _selectedBrands = [];
    _selectedSeatingCapacity = [];
    _airCondition = false;
    _nonAirCondition = false;
    _isFilterActive = false;
    if(willUpdate) {
      update();
    }
  }

  void setMinAndMaxPrice(double lower, double upper, {bool willUpdate = true}) {
    _minPrice = lower;
    _maxPrice = upper;
    if(willUpdate) {
      update();
    }
  }

  void addOrRemoveSeatingCapacity(String count) {
    if(_selectedSeatingCapacity.contains(count)) {
      _selectedSeatingCapacity.removeWhere((i)=> (i==count));
    } else {
      _selectedSeatingCapacity.add(count);
    }
    update();
  }

  void addOrRemoveBrand(int id) {
    if(_selectedBrands.contains(id)) {
      _selectedBrands.removeWhere((i)=> (i==id));
    } else {
      _selectedBrands.add(id);
    }
    update();
  }

  void toggleAirCondition() {
    _airCondition = !_airCondition;
    update();
  }

  void toggleNonAirCondition() {
    _nonAirCondition = !_nonAirCondition;
    update();
  }

  Future<void> getTaxiProviderReviewDetails(int providerId) async {
    _providerReviewDetails = null;
    _providerReviewDetails = await taxiVendorServiceInterface.getTaxiProviderReviewDetails(id: providerId);
    update();
    _providerReviewList = _providerReviewDetails!.reviews;
  }

  bool isProviderOpenNow(bool active, List<Schedules>? schedules) {
    if(isProviderClosed(true, active, schedules)) {
      return false;
    }
    int weekday = DateTime.now().weekday;
    if(weekday == 7) {
      weekday = 0;
    }
    for(int index=0; index<schedules!.length; index++) {
      if(weekday == schedules[index].day
          && DateConverter.isAvailable(schedules[index].openingTime, schedules[index].closingTime)) {
        return true;
      }
    }
    return false;
  }

  bool isProviderClosed(bool today, bool active, List<Schedules>? schedules) {
    if(!active) {
      return true;
    }
    DateTime date = DateTime.now();
    if(!today) {
      date = date.add(const Duration(days: 1));
    }
    int weekday = date.weekday;
    if(weekday == 7) {
      weekday = 0;
    }
    for(int index=0; index<schedules!.length; index++) {
      if(weekday == schedules[index].day) {
        return false;
      }
    }
    return true;
  }

  bool isScheduleAllowed(int? providerId) {
    // Only the loaded provider's own flag may restrict scheduling — an unknown
    // or not yet fetched provider keeps it open.
    if(providerId == null || _taxiVendor?.id != providerId) {
      return true;
    }
    return _taxiVendor!.scheduleOrder ?? true;
  }

}

class _FilterSnapshot {
  final double minPrice;
  final double maxPrice;
  final List<int> brands;
  final List<String> seating;
  final bool airCondition;
  final bool nonAirCondition;

  _FilterSnapshot({this.minPrice = 0, this.maxPrice = 0, this.brands = const [], this.seating = const [], this.airCondition = false, this.nonAirCondition = false});

  factory _FilterSnapshot.of(TaxiVendorController c) => _FilterSnapshot(
    minPrice: c._minPrice, maxPrice: c._maxPrice, brands: List<int>.from(c._selectedBrands),
    seating: List<String>.from(c._selectedSeatingCapacity), airCondition: c._airCondition, nonAirCondition: c._nonAirCondition,
  );

  void restore(TaxiVendorController c) {
    c._minPrice = minPrice;
    c._maxPrice = maxPrice;
    c._selectedBrands = List<int>.from(brands);
    c._selectedSeatingCapacity = List<String>.from(seating);
    c._airCondition = airCondition;
    c._nonAirCondition = nonAirCondition;
  }
}

// SUMMARY
// State for a rental provider's page. Holds the provider details, its banners, review
// list and vehicle list with the category and price/brand/seating/AC filters applied,
// and answers whether the provider is open now and whether it takes scheduled trips.
