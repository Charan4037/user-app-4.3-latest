import 'dart:collection';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart/common/widgets/custom_loader.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/location/controllers/location_controller.dart';
import 'package:sixam_mart/features/location/domain/models/prediction_model.dart';
import 'package:sixam_mart/features/location/domain/models/zone_data_model.dart';
import 'package:sixam_mart/features/location/domain/models/zone_response_model.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart' as booked_trip;
import 'package:sixam_mart/features/rental_module/helper/rental_cart_builder.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/rental_location_confirm_screen.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/controllers/taxi_cart_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart_model.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/domain/services/taxi_location_service_interface.dart';
import 'package:sixam_mart/common/models/config_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/marker_helper.dart';
import 'package:sixam_mart/util/images.dart';

typedef _FlowSetup = ({
  String tripType, int duration, AddressModel? from, AddressModel? to,
  DateTime? date, DateTime? time, DateTime? start, DateTime? returnAt, bool pickCurrentTime,
});

class TaxiLocationController extends GetxController implements GetxService {
  final TaxiLocationServiceInterface taxiLocationServiceInterface;

  TaxiLocationController({required this.taxiLocationServiceInterface});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isButtonClick = false;
  bool get isButtonClick => _isButtonClick;

  LatLng _initialPosition = LatLng(
    double.parse(Get.find<SplashController>().configModel!.defaultLocation!.lat ?? '0'),
    double.parse(Get.find<SplashController>().configModel!.defaultLocation!.lng ?? '0'),
  );
  LatLng get initialPosition => _initialPosition;

  Set<Marker> _markers = {};
  Set<Marker> get markers => _markers;

  Set<Polygon> _polygons = {};
  Set<Polygon> get polygons => _polygons;

  final Map<PolylineId, Polyline> _polyLines = {};
  Map<PolylineId, Polyline> get polyLines => _polyLines;

  AddressModel? _fromAddress;
  AddressModel? get fromAddress => _fromAddress;

  AddressModel? _toAddress;
  AddressModel? get toAddress => _toAddress;

  List<AddressModel>? _historyAddress;
  List<AddressModel>? get historyAddress => _historyAddress;

  List<PredictionModel>? _locationSuggestions;
  List<PredictionModel>? get locationSuggestions => _locationSuggestions;

  void updateLocationSuggestions(List<PredictionModel>? suggestions, {bool notify = true}) {
    _locationSuggestions = suggestions;
    if (notify) update();
  }

  final MarkerId fromMarkerId = const MarkerId('from_marker');
  final MarkerId toMarkerId = const MarkerId('to_marker');

  final TextEditingController _formTextEditingController = TextEditingController();
  TextEditingController get formTextEditingController => _formTextEditingController;

  final TextEditingController _toTextEditingController = TextEditingController();
  TextEditingController get toTextEditingController => _toTextEditingController;

  TextEditingController estimateTimeController = TextEditingController();
  TextEditingController estimateDayController = TextEditingController();

  double? _distance = -1;
  double? get distance => _distance;

  double? _duration = -1;
  double? get duration => _duration;

  LatLng? _measuredFrom;
  LatLng? _measuredTo;

  bool _isFormSelected = true;
  bool get isFormSelected => _isFormSelected;

  bool _showFromToMarker = false;
  bool get showFromToMarker => _showFromToMarker;

  bool _updateAddAddressData = true;

  bool _isCameraMoving = false;
  bool get isCameraMoving => _isCameraMoving;

  bool _buttonDisabled = true;
  bool get buttonDisabled => _buttonDisabled;

  Uint8List? _mapScreenshot;
  Uint8List? get mapScreenshot => _mapScreenshot;

  /// Top padding the snapshotted [GoogleMap] is built with (taxi_location_screen).
  /// Map padding shifts the camera, so the route is framed below the capture's
  /// midpoint — the crop has to follow it or the markers end up near an edge.
  static const double _mapTopPadding = 140;

  /// takeSnapshot() returns the whole map widget: a tall, near-full-screen portrait
  /// image. Every screen that shows it does so as a wide strip, so displaying it
  /// raw forces a choice between stretching it (skewed roads) and cropping most of
  /// its height away at paint time (decoding rows that are never drawn).
  ///
  /// Cropping once, here, removes that choice: consumers get an image already
  /// shaped like their box. Returns the original bytes unchanged if anything fails
  /// or if the capture is already short enough.
  Future<Uint8List> _cropSnapshotToStrip(Uint8List bytes, double targetAspectRatio) async {
    ui.Image? source;
    ui.Image? cropped;
    try {
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      source = (await codec.getNextFrame()).image;
      final int sourceWidth = source.width;
      final int sourceHeight = source.height;

      final int cropHeight = (sourceWidth / targetAspectRatio).round();
      if (cropHeight <= 0 || cropHeight >= sourceHeight) {
        return bytes;
      }

      // Where the camera actually centred the route, in capture pixels.
      final double paddingInCapture = _mapTopPadding * (sourceHeight / Get.height);
      final double routeCentre = (sourceHeight + paddingInCapture) / 2;
      final double top = (routeCentre - cropHeight / 2).clamp(0, (sourceHeight - cropHeight).toDouble());

      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);
      canvas.drawImageRect(
        source,
        Rect.fromLTWH(0, top, sourceWidth.toDouble(), cropHeight.toDouble()),
        Rect.fromLTWH(0, 0, sourceWidth.toDouble(), cropHeight.toDouble()),
        Paint(),
      );
      cropped = await recorder.endRecording().toImage(sourceWidth, cropHeight);
      final ByteData? data = await cropped.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List() ?? bytes;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('map snapshot crop failed, using raw capture: $e');
      }
      return bytes;
    } finally {
      source?.dispose();
      cropped?.dispose();
    }
  }

  static const String defaultTripType = 'hourly';

  String _tripType = defaultTripType;
  String get tripType => _tripType;

  // Driver-driven and self-driven are the two rental flows. Nothing is sent for this yet, so the
  // choice only lives here until the backend carries it.
  bool _isSelfDrive = false;
  bool get isSelfDrive => _isSelfDrive;

  // What each flow may be booked as is the platform's decision, so it is read from the config and
  // only falls back when an older server sends none.
  static List<String> bookableTripTypes(bool isSelfDrive) {
    final RentalFlow? flow = isSelfDrive
        ? Get.find<SplashController>().configModel?.rentalTripTypes?.selfDriven
        : Get.find<SplashController>().configModel?.rentalTripTypes?.driverDriven;
    if(flow != null && flow.types.isNotEmpty) {
      return flow.types;
    }
    return isSelfDrive ? _fallbackSelfTripTypes : _fallbackDriverTripTypes;
  }

  static bool get isSelfDriveBookable {
    return Get.find<SplashController>().configModel?.rentalTripTypes?.selfDriven?.bookable ?? false;
  }

  static const List<String> _fallbackDriverTripTypes = ['hourly', 'day_wise', 'one_way', 'round_way'];
  static const List<String> _fallbackSelfTripTypes = ['hourly', 'day_wise'];

  // Hours on an hourly trip, days on a day-wise one — the two types that are paid by duration.
  int _tripDuration = 1;
  int get tripDuration => _tripDuration;

  DateTime? _selectedTripDate;
  DateTime? get selectedTripDate => _selectedTripDate;

  DateTime? _selectedTripTime;
  DateTime? get selectedTripTime => _selectedTripTime;

  DateTime? _finalTripDateTime = DateTime.now();
  DateTime? get finalTripDateTime => _finalTripDateTime;

  // When the trip comes back, on a round trip. Null on every other type.
  DateTime? _returnTripDateTime;
  DateTime? get returnTripDateTime => _returnTripDateTime;

  bool _pickCurrentTime = true;
  bool get pickCurrentTime => _pickCurrentTime;

  List<ZoneDataModel>? _zoneList;
  List<ZoneDataModel>? get zoneList => _zoneList;

  bool _inZone = true;
  bool get inZone => _inZone;

  void takeCurrentTime(bool val, {bool willUpdate = true}) {
    _pickCurrentTime = val;
    if(willUpdate) {
      update();
    }
  }

  void buttonClicked(bool status) {
    _isButtonClick = status;
    update();
  }

  void selectLocationType({required bool isForm, bool willUpdate = true}) {
    _isFormSelected = isForm;
    if(willUpdate) {
      update();
    }
  }

  void setSelfDrive(bool isSelfDrive, {bool willUpdate = true}) {
    _isSelfDrive = isSelfDrive;
    if(isSelfDrive && !bookableTripTypes(true).contains(_tripType)) {
      // A trip the customer drives cannot stay on a type only a provider's driver can take.
      selectTripType(bookableTripTypes(true).first, willUpdate: false);
    }
    if(willUpdate) {
      update();
    }
  }

  // What each flow was last set up with, so switching back to it does not start it over.
  final Map<bool, _FlowSetup> _flowSetups = {};

  // The setup a search edit started from, put back when the edit is left without updating.
  ({bool isSelfDrive, _FlowSetup setup, Map<bool, _FlowSetup> flowSetups})? _setupBeforeEdit;

  _FlowSetup get _currentSetup => (
    tripType: _tripType, duration: _tripDuration, from: _fromAddress, to: _toAddress,
    date: _selectedTripDate, time: _selectedTripTime, start: _finalTripDateTime,
    returnAt: _returnTripDateTime, pickCurrentTime: _pickCurrentTime,
  );

  void switchDriveMode(bool isSelfDrive) {
    _flowSetups[_isSelfDrive] = _currentSetup;
    final _FlowSetup? saved = _flowSetups[isSelfDrive];
    if(saved == null || !bookableTripTypes(isSelfDrive).contains(saved.tripType)) {
      resetTripSetup(willUpdate: false);
      setSelfDrive(isSelfDrive);
      return;
    }
    _isSelfDrive = isSelfDrive;
    _restoreSetup(saved);
  }

  void beginSetupEdit() {
    _setupBeforeEdit = (isSelfDrive: _isSelfDrive, setup: _currentSetup, flowSetups: Map<bool, _FlowSetup>.of(_flowSetups));
  }

  void discardSetupEdit() {
    final before = _setupBeforeEdit;
    _setupBeforeEdit = null;
    if(before == null) {
      return;
    }
    _isSelfDrive = before.isSelfDrive;
    _flowSetups..clear()..addAll(before.flowSetups);
    _restoreSetup(before.setup);
  }

  void _restoreSetup(_FlowSetup saved) {
    _tripType = saved.tripType;
    _tripDuration = saved.duration;
    _selectedTripDate = saved.date;
    _selectedTripTime = saved.time;
    // A start of "now" kept from earlier is already in the past.
    _finalTripDateTime = saved.pickCurrentTime ? DateTime.now() : saved.start;
    _returnTripDateTime = saved.returnAt;
    _pickCurrentTime = saved.pickCurrentTime;
    _markers.clear();
    _polyLines.clear();
    setAddressFromUpdate(saved.from, saved.to);
    syncTripDurationFields();
    update();
  }

  void forgetFlowSetups() {
    _flowSetups.clear();
  }

  // A trip driven to a place is priced by its route, which the new pickers never ask the maps API for.
  Future<bool> ensureTripRouteMetrics() async {
    if(!destinationTripTypes.contains(_tripType)) {
      return true;
    }
    final double? fromLat = double.tryParse(_fromAddress?.latitude ?? '');
    final double? fromLng = double.tryParse(_fromAddress?.longitude ?? '');
    final double? toLat = double.tryParse(_toAddress?.latitude ?? '');
    final double? toLng = double.tryParse(_toAddress?.longitude ?? '');
    if(fromLat == null || fromLng == null || toLat == null || toLng == null) {
      return false;
    }

    final LatLng from = LatLng(fromLat, fromLng);
    final LatLng to = LatLng(toLat, toLng);
    // The sheet re-checks the route on every return from the pickers and again on continue.
    if(from != _measuredFrom || to != _measuredTo || (_distance ?? -1) <= 0) {
      await _measureRoute(from, to);
    }

    if(_distance == null || _distance! <= 0) {
      update();
      return false;
    }

    // The cart refuses a one way trip whose hours are not above zero, and maps does not always
    // answer with a duration.
    if(_duration == null || _duration! <= 0) {
      _duration = _distance! / _fallbackSpeedKmPerHour;
    }
    update();
    return true;
  }

  double? get chargedDistance => chargedDistanceFor(_tripType);

  // A round trip is charged for the whole journey, so the route is counted both ways.
  double? chargedDistanceFor(String? tripType) {
    if(_toAddress == null || _distance == null || _distance! <= 0) {
      return null;
    }
    return tripType == 'round_way' ? _distance! * 2 : _distance;
  }

  static String get distanceUnitLabel {
    final ConfigModel? config = Get.find<SplashController>().configModel;
    final String? label = config?.distanceUnitLabel ?? config?.distanceUnit?.label;
    return (label != null && label.trim().isNotEmpty) ? label.trim() : 'km'.tr;
  }

  static const double _fallbackSpeedKmPerHour = 40;

  void setTripDuration(int duration) {
    _tripDuration = duration;
    syncTripDurationFields();
    update();
  }

  // The cart and the checkout still read the trip length from these text fields.
  void syncTripDurationFields() {
    estimateTimeController.text = '$_tripDuration';
    estimateDayController.text = '$_tripDuration';
  }

  void selectTripType(String type, {bool willUpdate = true}) {
    if(type != _tripType) {
      // The count carries no meaning across types, so 4 hours must not become 4 days.
      _tripDuration = 1;
    }
    _tripType = type;
    if(willUpdate) {
      update();
    }
  }

  void updateCameraMovingStatus(bool status){
    _isCameraMoving = status;
    if (status && !_showFromToMarker) _isLoading = true;
    update();
  }

  void setTripDate(DateTime? date, {bool willUpdate = true}) {
    _selectedTripDate = date;
    if(willUpdate) {
      update();
    }
  }

  void setTripTime(DateTime? date, {bool willUpdate = true}) {
    _selectedTripTime = date;
    if(willUpdate) {
      update();
    }
  }

  void setFinalTripDateTime(DateTime? date) {
    _finalTripDateTime = date;
    update();
  }

  void setTripStartNow() {
    final DateTime now = DateTime.now();
    _selectedTripDate = now;
    _selectedTripTime = now;
    _pickCurrentTime = true;
    _finalTripDateTime = now;
    update();
  }

  // A provider that takes no scheduled trips gets a round trip that leaves now; one carried in
  // from a search with a later start would otherwise reach the booking.
  void startRoundTripNowIfUnscheduled(bool scheduleAllowed) {
    if(scheduleAllowed || _tripType != 'round_way' || _finalTripDateTime == null
        || !DateConverter.isAfterCurrentDateTime(_finalTripDateTime!)) {
      return;
    }
    setTripStartNow();
  }

  // The types that are driven to somewhere, and so have to be told where.
  static const List<String> destinationTripTypes = ['one_way', 'round_way'];

  // The wording each type the API names is shown under, wherever a trip is summarised.
  static const Map<String, String> _tripTypeLabels = {
    'hourly': 'hour_wise', 'day_wise': 'day_wise', 'monthly': 'month_wise',
    'one_way': 'one_way', 'round_way': 'round_way', 'distance_wise': 'distance_wise',
  };

  static String tripTypeLabelOf(String tripType) => (_tripTypeLabels[tripType] ?? tripType).tr;

  static String durationUnitOf(String tripType) {
    if(tripType == 'day_wise') {
      return 'days';
    }
    if(tripType == 'monthly') {
      return 'months';
    }
    return 'hours';
  }

  String? get tripScheduleLabel {
    if(_finalTripDateTime == null) {
      return null;
    }
    final String start = DateConverter.tripDateTimeLabel(_finalTripDateTime!);

    // A round trip needs both moments, so a start on its own is not yet a schedule.
    if(_tripType == 'round_way') {
      return _returnTripDateTime == null
          ? null : '$start  -  ${DateConverter.tripDateTimeLabel(_returnTripDateTime!)}';
    }
    return start;
  }

  // What the trip is still missing before vehicles can be searched for it, as the message to show.
  String? get tripSetupError {
    if(_fromAddress == null) {
      return 'please_set_pickup_location';
    }
    if(destinationTripTypes.contains(_tripType) && _toAddress == null) {
      return 'please_add_destination';
    }
    if(_tripType == 'round_way' && _returnTripDateTime == null) {
      return 'please_select_return_date_and_time';
    }
    return null;
  }

  // The home card shows the account address before anything is picked, and the search, the vehicle
  // details and the cart all read the pickup itself rather than that label, so it is set up with it.
  void setAccountPickupAddress() {
    if(_fromAddress != null) {
      return;
    }
    final AddressModel? saved = _accountPickupAddress;
    if(saved == null) {
      return;
    }
    _initialPosition = LatLng(double.parse(saved.latitude!), double.parse(saved.longitude!));
    _fromAddress = saved;
    _formTextEditingController.text = saved.address ?? '';
  }

  // The pickup the home card shows: the one picked, or the account address while none is.
  AddressModel? get pickupOrAccountAddress => _fromAddress ?? _accountPickupAddress;

  AddressModel? get _accountPickupAddress {
    final AddressModel? saved = AddressHelper.getUserAddressFromSharedPref();
    if(double.tryParse(saved?.latitude ?? '') == null || double.tryParse(saved?.longitude ?? '') == null) {
      return null;
    }
    return saved;
  }

  // Changing the flow or the trip type leaves what was set up for the old one meaningless. The
  // pickup goes back to the address the account is set up with.
  void resetTripSetup({bool willUpdate = true}) {
    _formTextEditingController.text = '';
    _toTextEditingController.text = '';
    _fromAddress = null;
    _toAddress = null;
    _showFromToMarker = false;
    _markers.clear();
    _polyLines.clear();
    _tripDuration = 1;
    _selectedTripDate = null;
    _selectedTripTime = null;
    _finalTripDateTime = DateTime.now();
    _returnTripDateTime = null;
    _pickCurrentTime = true;
    setAccountPickupAddress();
    if(willUpdate) {
      update();
    }
  }

  // Opening the module starts a new search; it runs from initState, before anything reads it.
  void initialTripSetup() {
    _tripType = defaultTripType;
    _isSelfDrive = false;
    resetTripSetup(willUpdate: false);
  }

  // Rebooking sets up a booked trip again, starting now. The order matters: the driving option can move the
  // type, and a new type resets the duration.
  void prefillFromTrip(booked_trip.TripDetailsModel trip) {
    resetTripSetup(willUpdate: false);
    setSelfDrive(trip.drivenBy == 'self' && isSelfDriveBookable);

    final List<String> bookable = bookableTripTypes(_isSelfDrive);
    selectTripType(bookable.contains(trip.tripType) ? trip.tripType! : bookable.first, willUpdate: false);

    final bool isDestinationTrip = destinationTripTypes.contains(_tripType);
    if(!isDestinationTrip) {
      _tripDuration = _bookedDuration(trip);
      syncTripDurationFields();
    }

    // A self driven trip is collected from the provider, so its stored pickup is not the customer's address.
    final AddressModel? pickup = _isSelfDrive ? null : _addressOf(trip.pickupLocation);
    setAddressFromUpdate(pickup ?? _fromAddress, isDestinationTrip ? _addressOf(trip.destinationLocation) : null);

    if(_tripType == 'round_way' && trip.scheduleAt != null && trip.returnAt != null) {
      _returnTripDateTime = RentalCartBuilder.returnKeepingLength(
        bookedStart: DateConverter.dateTimeStringToDate(trip.scheduleAt!),
        bookedReturn: DateConverter.dateTimeStringToDate(trip.returnAt!),
        newStart: _finalTripDateTime ?? DateTime.now(),
      );
    }
    update();
  }

  int _bookedDuration(booked_trip.TripDetailsModel trip) {
    if((trip.duration ?? 0) > 0) {
      return trip.duration!;
    }
    // Estimated hours cannot be read back as months.
    if(_tripType == 'monthly') {
      return 1;
    }
    final double hours = trip.estimatedHours ?? 0;
    final int length = (_tripType == 'day_wise' ? hours / 24 : hours).round();
    return length > 0 ? length : 1;
  }

  AddressModel? _addressOf(booked_trip.PickupLocation? location) {
    if(double.tryParse(location?.lat ?? '') == null || double.tryParse(location?.lng ?? '') == null) {
      return null;
    }
    return AddressModel(
      address: location!.locationName, addressType: location.locationType ?? 'others',
      latitude: location.lat, longitude: location.lng,
    );
  }

  void setReturnTripDateTime(DateTime? date) {
    _returnTripDateTime = date;
    update();
  }

  void disableButton() {
    _buttonDisabled = true;
    update();
  }

  Future<void> clearAddress(bool isFrom) async{
    if(isFrom){
      _formTextEditingController.text = '';
      _fromAddress = null;
    }else{
      _toTextEditingController.text = '';
      _toAddress = null;
    }
    _showFromToMarker = false;
    _markers.clear();
    _polyLines.clear();
    update();
  }

  void initialSetup({bool preserveEstimate = false}) {
    _fromAddress = null;
    _toAddress = null;
    _formTextEditingController.text = '';
    _toTextEditingController.text = '';
    if (!preserveEstimate) {
      estimateTimeController.text = '';
      estimateDayController.text = '';
    }
    // The start goes back to now, so what was picked around it cannot stay: a round trip kept its
    // old return and showed it against a start that no longer exists.
    _finalTripDateTime = DateTime.now();
    _selectedTripDate = null;
    _selectedTripTime = null;
    _returnTripDateTime = null;
    _pickCurrentTime = true;
    _showFromToMarker = false;
    _markers.clear();
    _polyLines.clear();
    // A new setup still starts from somewhere: the account address, never an empty pickup.
    setAccountPickupAddress();
  }

  void fromToEnable() {
    _showFromToMarker = true;
  }

  void setAddressFromUpdate(AddressModel? from, AddressModel? to) {
    _showFromToMarker = (to == null || from == null) ? false : true;
    _fromAddress = from;
    _toAddress = to;
    _formTextEditingController.text = from?.address??'';
    _toTextEditingController.text = to?.address??'';
  }

  Future<Position?> getInitialLocation(AddressModel? address, GoogleMapController? mapController) async {
    Position? position;

    try {
      if(address == null){
        await Geolocator.requestPermission();
        position = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
        _initialPosition = LatLng(position.latitude, position.longitude);
      }else{
        _initialPosition = LatLng(double.parse(address.latitude!), double.parse(address.longitude!));
        _formTextEditingController.text = address.address??'';
        _fromAddress = address;
      }
      if(mapController != null) {
        mapController.animateCamera(CameraUpdate.newLatLngZoom(_initialPosition, 17));
      }
      update();
    }catch(_){}
    return position;
  }

  // The address of where the device is right now, for the Current location row. It stays null while location is
  // not allowed or off, so the row never offers an address the app has not actually found.
  String? _currentLocationAddress;
  String? get currentLocationAddress => _currentLocationAddress;

  Future<void> loadCurrentLocationAddress() async {
    _currentLocationAddress = null;
    try {
      final LocationPermission permission = await Geolocator.checkPermission();
      final bool allowed = permission == LocationPermission.whileInUse || permission == LocationPermission.always;
      if(allowed && await Geolocator.isLocationServiceEnabled()) {
        final Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 8)),
        );
        _currentLocationAddress = await Get.find<LocationController>().getAddressFromGeocode(LatLng(position.latitude, position.longitude));
      }
    } catch(_) {
      _currentLocationAddress = null;
    }
    update();
  }

  Future<void> getCurrentLocation(GoogleMapController? mapController) async {
    AddressModel? address = await Get.find<LocationController>().getCurrentLocation(false, mapController: mapController);
    if(_isFormSelected) {
      _formTextEditingController.text = address.address!;
      setFromAddress(address, mapController);
    }else {
      _toTextEditingController.text = address.address!;
      setToAddress(address, mapController);
    }
  }

  Future<void> getZoneList() async {
    List<ZoneDataModel>? zones = await taxiLocationServiceInterface.getZoneList();
    if (zones != null) {
      _zoneList = [];
      _zoneList!.addAll(zones);
    }
    update();
  }

  Future<void> setLocationFromPlace(String? placeID, String? address, bool isFrom, GoogleMapController? mapController) async {
    Get.dialog(const CustomLoaderWidget(), barrierDismissible: false);

    LatLng latLng = await taxiLocationServiceInterface.getPlaceDetails(placeID);

    AddressModel address0 = AddressModel(
      address: address, addressType: 'others', latitude: latLng.latitude.toString(),
      longitude: latLng.longitude.toString(),
      contactPersonName: AddressHelper.getUserAddressFromSharedPref()!.contactPersonName,
      contactPersonNumber: AddressHelper.getUserAddressFromSharedPref()!.contactPersonNumber,
    );
    ZoneResponseModel response0 = await Get.find<LocationController>().getZone(address0.latitude, address0.longitude, false);

    bool inZone = false;
    if(response0.zoneIds.isNotEmpty && isFrom) {
      inZone = await taxiLocationServiceInterface.checkInZone(address0.latitude.toString(), address0.longitude.toString(), response0.zoneIds[0]);
      _inZone = inZone;
    }

    ///create polygon
    await _createPolygon(isFrom ? inZone : true);

    ///Data setup
    if (response0.isSuccess && inZone && isFrom) {
      address0.zoneId =  response0.zoneIds[0];
      address0.zoneIds = [];
      address0.zoneIds!.addAll(response0.zoneIds);
      address0.zoneData = [];
      address0.zoneData!.addAll(response0.zoneData);
      _formTextEditingController.text = address0.address!;

      setFromAddress(address0, mapController);

    } else if(!isFrom) {
      _toTextEditingController.text = address0.address!;
      setToAddress(address0, mapController);

    } else {
      showCustomSnackBar(response0.message);
    }

    Get.back();
    update();
  }

  Future<void> setFromAddress(AddressModel addressModel, GoogleMapController? mapController) async {
    _fromAddress = addressModel;
    LatLng from = LatLng(double.parse(_fromAddress!.latitude!), double.parse(_fromAddress!.longitude!));

    mapController?.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(target: from, zoom: 17)));

    update();
  }

  Future<void> setToAddress(AddressModel addressModel, GoogleMapController? mapController) async {
    _toAddress = addressModel;
    LatLng to = LatLng(double.parse(_toAddress!.latitude!), double.parse(_toAddress!.longitude!));
    mapController?.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(target: to, zoom: 17)));

    update();
  }

  Future<void> getHistoryAddresses() async {
    _historyAddress = await taxiLocationServiceInterface.getSearchAddresses();

    update();
  }

  Future<void> setSuggestionAddress(AddressModel address, GoogleMapController? mapController) async{
    if(_isFormSelected) {
      _formTextEditingController.text = address.address!;
      setFromAddress(address, mapController);
    }else {
      _toTextEditingController.text = address.address!;
      setToAddress(address, mapController);
    }
  }

  Future<void> setFromToMarker(GoogleMapController? mapController, {required LatLng from, required LatLng to, bool canUpdateProfile = false, UserData? userData, clickFromButton = true, VehicleModel? vehicle, AddressModel? fromAddress}) async {
    _isLoading = true;
    if(clickFromButton) {
      update();
    }
    final BitmapDescriptor fromMarkerIcon = await MarkerHelper.cachedAssetBitmapDescriptor(Images.taxiPickup, height: clickFromButton ? 30 : 40);
    final BitmapDescriptor toMarkerIcon = await MarkerHelper.cachedAssetBitmapDescriptor(Images.taxiDestination, height: clickFromButton ? 30 : 40);


    _showFromToMarker = true;

    _markers = {};
    Marker fromMarker = Marker(
      markerId: fromMarkerId, position: from,
      infoWindow: InfoWindow(
        title: 'pickup'.tr,
        onTap: () {
          if (kDebugMode) {
            debugPrint("Tapped on info window of pickup");
          }
        },
      ),
      icon: fromMarkerIcon,
    );
    _markers.add(fromMarker);
    Marker toMarker = Marker(
      markerId: toMarkerId, position: to,
      infoWindow: InfoWindow(
        title: 'destination'.tr,
        onTap: () {
          if (kDebugMode) {
            debugPrint("Tapped on info window of destination");
          }
        },
      ),
      icon: toMarkerIcon,
    );
    _markers.add(toMarker);


    if(!clickFromButton) {
      await mapController?.animateCamera(CameraUpdate.newLatLngBounds(_boundsFromLatLngList([from, to]), 150));

    } else {
      try {
        await _placePositionForScreenshot(from: from, to: to, mapController: mapController);
      }catch(e) {
        debugPrint('bound: $e');
      }
    }
    Future.delayed(const Duration(milliseconds: 500), () {
      mapController?.showMarkerInfoWindow(fromMarkerId);
    });

    try{
      await generatePolyLines(from: from, to: to);
    }catch(e) {
      debugPrint('route: $e');
    }


    _distance = -1;
    _duration = -1;
    if(clickFromButton) {
      await _measureRoute(from, to);

      if(fromAddress != null) {
        _showCartWarning(fromAddress);
      }

    }
    if (kDebugMode) {
      debugPrint('--------------distance------ : $_distance');
    }

    /// Normal flow for address select.
    if(!canUpdateProfile && clickFromButton) {

      if(_distance != null && _distance! > 0) {
        await Future.delayed(const Duration(milliseconds: 600)).then((value) async{
          Uint8List? mapImage = await mapController!.takeSnapshot();
          if(mapImage!= null) {
            _mapScreenshot = await _cropSnapshotToStrip(mapImage, RentalLocationConfirmScreen.mapStripAspectRatio(Get.size));
            await _setAddressesInSharedPref(_toAddress!);
            if(Get.previousRoute == '/TaxiLocationSuggestionScreen') {
              Get.off(()=> RentalLocationConfirmScreen(vehicle: vehicle));
            } else {
              Get.to(() => RentalLocationConfirmScreen(vehicle: vehicle));
            }
          }
        });
      } else {
        showCustomSnackBar('locations_can_not_be_same'.tr);
      }


    } else if(userData != null && clickFromButton) { /// User details update..
      CartLocation pick = CartLocation(lat: _fromAddress!.latitude, lng: _fromAddress!.longitude, locationName: _fromAddress!.address, locationType: _fromAddress!.addressType);
      CartLocation destination = CartLocation(lat: _toAddress!.latitude, lng: _toAddress!.longitude, locationName: _toAddress!.address, locationType: _toAddress!.addressType);
      CarCart cart = CarCart(
        applyMethod: true, distance: chargedDistanceFor(userData.rentalType), destinationTime: userData.destinationTime,
        rentalType: userData.rentalType, estimatedHour: '${userData.estimatedHours??0}',
        pickupLocation: pick, destinationLocation: destination,
      );
      await Get.find<TaxiCartController>().updateUserData(cart: cart, userId: userData.id!).then((success) {
        if(success) {
          // Reset transient map state (markers/polylines) but keep the selected
          // addresses so the screen we return to still shows them — a plain
          // initialSetup() would blank both address fields.
          final AddressModel? selectedFrom = _fromAddress;
          final AddressModel? selectedTo = _toAddress;
          initialSetup();
          setAddressFromUpdate(selectedFrom, selectedTo);
          Get.back();
          Get.find<TaxiCartController>().getCarCartList();
        }
      });
    }
    _isLoading = false;
    update();
  }

  Future<void> _showCartWarning(AddressModel address) async{
    if(address.zoneIds != null && Get.find<TaxiCartController>().cartList.isNotEmpty) {
      List<int>? providerZones = Get.find<TaxiCartController>().cartList[0].provider!.pickupZoneId??[];

      if(!_hasIntersection(providerZones, address.zoneIds!)) {
        showCustomSnackBar('your_cart_has_been_cleared_as_the_selected_zone_does_not_support_the_previous_pickup_point'.tr, showDuration: 10);
      }
    }
  }

  bool _hasIntersection(List<int> list1, List<int> list2) {
    return list1.toSet().intersection(list2.toSet()).isNotEmpty;
  }

  double _getBearing(LatLng start, LatLng end) {
    double lat1 = start.latitude * pi / 180;
    double lon1 = start.longitude * pi / 180;
    double lat2 = end.latitude * pi / 180;
    double lon2 = end.longitude * pi / 180;

    double dLon = lon2 - lon1;

    if (dLon <= 0 && dLon >= -0.0005) {
      return 90; // If longitude is same, force horizontal direction
    }

    double y = sin(dLon) * cos(lat2);
    double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);

    double bearing = atan2(y, x);
    return (bearing * 90 / pi + 180) % 180; // Convert to degrees (0-360)
  }

  Future<void> _setAddressesInSharedPref(AddressModel address) async {
    _historyAddress ??= [];

    // Prevent duplicate entries
    _historyAddress!.removeWhere((item) => item.address == address.address);

    // Insert at the beginning
    _historyAddress!.insert(0, address);

    // Keep only the last 5 addresses
    _historyAddress = _historyAddress!.take(5).toList();

    // Save to shared preferences
    await taxiLocationServiceInterface.saveSearchAddress(_historyAddress!);
  }

  Future<List<LatLng>> generatePolyLines({required LatLng from, required LatLng to}) async {
    List<LatLng> polylineCoordinates = [];
    List<LatLng> results = await _getRouteBetweenCoordinates(from, to);
    if (results.isNotEmpty) {
      polylineCoordinates.addAll(results);
    } else {
      showCustomSnackBar('route_not_found'.tr);
    }
    PolylineId polyId = const PolylineId('my_polyline');
    Polyline polyline = Polyline(
      polylineId: polyId,
      points: polylineCoordinates,
      width: 3,
      color: Get.isDarkMode ? Theme.of(Get.context!).primaryColor : Colors.black,
    );
    _polyLines[polyId] = polyline;
    update();
    return polylineCoordinates;
  }

  /// Where the fit search starts. The search only ever zooms *out*, so this also
  /// caps how tight a short trip can be framed — too low and a 1km route is shown
  /// across half a city.
  static const double _screenshotStartZoom = 16;

  /// Step the fit search zooms out by. Coarser than the original 0.1 to keep the
  /// number of camera round-trips roughly the same now that it starts closer in.
  static const double _screenshotZoomStep = 0.25;

  /// Breathing room left around the route once it fits, in zoom levels. Each level
  /// halves the scale, so this is 4x the visible area per level — the previous
  /// value of 2 framed the route across ~16x the area it needed.
  static const double _screenshotZoomPadding = 0.5;

  /// Floor for the fit search, so a bad bounds value cannot spin forever.
  static const double _screenshotMinZoom = 3;

  Future<void> _placePositionForScreenshot({required LatLng from, required LatLng to, GoogleMapController? mapController}) async {
    LatLngBounds? bounds;
    if(mapController != null) {
      bounds = _boundWithMaximumLatLngPoint([from, to]);
    }
    LatLng centerBounds = LatLng(
      (bounds!.northeast.latitude + bounds.southwest.latitude)/2,
      (bounds.northeast.longitude + bounds.southwest.longitude)/2,
    );
    double bearing = _getBearing(from, to);
    mapController!.moveCamera(CameraUpdate.newCameraPosition(CameraPosition(
      bearing: bearing, target: centerBounds, zoom: _screenshotStartZoom,
    )));
    await _zoomToFit(mapController, bounds, centerBounds, bearing, padding: _screenshotZoomPadding);
  }

  LatLngBounds _boundWithMaximumLatLngPoint(List<LatLng> list) {
    assert(list.isNotEmpty);
    var firstLatLng = list.first;
    var s = firstLatLng.latitude,
        n = firstLatLng.latitude,
        w = firstLatLng.longitude,
        e = firstLatLng.longitude;
    for (var i = 1; i < list.length; i++) {
      var latlng = list[i];
      s = min(s, latlng.latitude);
      n = max(n, latlng.latitude);
      w = min(w, latlng.longitude);
      e = max(e, latlng.longitude);
    }
    return LatLngBounds(southwest: LatLng(s, w), northeast: LatLng(n, e));
  }

  Future<void> _zoomToFit(GoogleMapController? controller, LatLngBounds? bounds, LatLng centerBounds, double bearing, {double padding = _screenshotZoomPadding}) async {
    bool keepZoomingOut = true;
    while(keepZoomingOut) {

      final LatLngBounds screenBounds = await controller!.getVisibleRegion();
      final double currentZoom = await controller.getZoomLevel();

      if(_fits(bounds!, screenBounds)) {
        keepZoomingOut = false;
        // Bearing is only reapplied here, on the final move, so the intermediate
        // steps do not re-rotate the camera on every iteration.
        controller.moveCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target: centerBounds,
          zoom: currentZoom - padding,
          bearing: bearing,
        )));
        break;
      }
      else if(currentZoom - _screenshotZoomStep <= _screenshotMinZoom) {
        // Bounds this large are almost certainly bad data; stop rather than spin.
        keepZoomingOut = false;
        controller.moveCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target: centerBounds,
          zoom: _screenshotMinZoom,
          bearing: bearing,
        )));
        break;
      }
      else {
        controller.moveCamera(CameraUpdate.newCameraPosition(CameraPosition(
          target: centerBounds,
          zoom: currentZoom - _screenshotZoomStep,
        )));
      }
    }
  }

  bool _fits(LatLngBounds fitBounds, LatLngBounds screenBounds) {
    final bool northEastLatitudeCheck = screenBounds.northeast.latitude >= fitBounds.northeast.latitude;
    final bool northEastLongitudeCheck = screenBounds.northeast.longitude >= fitBounds.northeast.longitude;

    final bool southWestLatitudeCheck = screenBounds.southwest.latitude <= fitBounds.southwest.latitude;
    final bool southWestLongitudeCheck = screenBounds.southwest.longitude <= fitBounds.southwest.longitude;

    return northEastLatitudeCheck && northEastLongitudeCheck && southWestLatitudeCheck && southWestLongitudeCheck;
  }

  LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;
    for (LatLng latLng in list) {
      if (x0 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > (x1 ?? 0)) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > (y1 ?? 0)) y1 = latLng.longitude;
        if (latLng.longitude < (y0 ?? 0)) y0 = latLng.longitude;
      }
    }
    return LatLngBounds(northeast: LatLng(x1!, y1!), southwest: LatLng(x0!, y0!));
  }

  Future<List<LatLng>> _getRouteBetweenCoordinates(LatLng origin, LatLng destination) async {
    List<LatLng> coordinates = [];
    Response response = await taxiLocationServiceInterface.getRouteBetweenCoordinates(origin, destination);
    if (response.statusCode == 200 && response.body["routes"] != null && response.body["routes"].isNotEmpty) {
      String encodedPolyline = response.body['routes'][0]['polyline']['encodedPolyline'];

      coordinates.addAll(_decodeEncodedPolyline(encodedPolyline));
    }
    return coordinates;
  }

  void updatePosition(LatLng? positionLatLng, bool fromAddress, GoogleMapController? mapController) async {
    if(_updateAddAddressData && positionLatLng != null) {
      _isLoading = true;
      update();

      ZoneResponseModel response0 = await Get.find<LocationController>().getZone(
          positionLatLng.latitude.toString(), positionLatLng.longitude.toString(), false);

      String addressFromGeocode = await Get.find<LocationController>().getAddressFromGeocode(
          LatLng(positionLatLng.latitude, positionLatLng.longitude));

      AddressModel address0 = AddressModel(
        address: addressFromGeocode,
        addressType: 'other',
        latitude: positionLatLng.latitude.toString(),
        longitude: positionLatLng.longitude.toString(),
        contactPersonName: AddressHelper.getUserAddressFromSharedPref()!.contactPersonName,
        contactPersonNumber: AddressHelper.getUserAddressFromSharedPref()!.contactPersonNumber,
      );

      bool inZone = false;
      if(fromAddress) {
        _inZone = false;
      }

      if(response0.zoneIds.isNotEmpty && fromAddress) {
        inZone = await taxiLocationServiceInterface.checkInZone(address0.latitude.toString(), address0.longitude.toString(), response0.zoneIds[0]);
        _inZone = inZone;
      }

      ///create polygon
      await _createPolygon(fromAddress ? inZone : true);

      ///Data setup
      if (response0.isSuccess && inZone && fromAddress) {
        address0.zoneId = response0.zoneIds[0];
        address0.zoneIds = [];
        address0.zoneIds!.addAll(response0.zoneIds);
        address0.zoneData = [];
        address0.zoneData!.addAll(response0.zoneData);
        _formTextEditingController.text = address0.address!;
        _fromAddress = address0;

      } else if(!fromAddress) {
        _toTextEditingController.text = address0.address!;
        _toAddress = address0;

      } else {
        showCustomSnackBar(response0.message);
      }
    } else {
      _updateAddAddressData = true;
    }

    _buttonDisabled = false;
    _isLoading = false;
    update();
  }

  Future<void> _createPolygon(bool inZone) async{
    if(inZone) {
      _polygons = {};
      update();
    } else {
      List<Polygon> polygonList = [];
      List<List<LatLng>> zoneLatLongList = [];

      for (var zoneModel in _zoneList!) {
        zoneLatLongList.add([]);
        zoneModel.formatedCoordinates?.forEach((coordinate) {
          zoneLatLongList[_zoneList!.indexOf(zoneModel)].add(LatLng(coordinate.lat!, coordinate.lng!));
        });
      }

      for (var zonesLatLng in zoneLatLongList) {
        polygonList.add(
          Polygon(
            polygonId: PolygonId('${zoneLatLongList.indexOf(zonesLatLng)}'),
            points: zonesLatLng,
            strokeWidth: 2,
            strokeColor: Get.theme.colorScheme.primary,
            fillColor: Get.theme.colorScheme.primary.withValues(alpha: .2),
          ),
        );
      }

      _polygons = HashSet<Polygon>.of(polygonList);
      update();
    }

  }

  List<LatLng> _decodeEncodedPolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;
      LatLng p = LatLng((lat / 1E5).toDouble(), (lng / 1E5).toDouble());
      poly.add(p);
    }
    return poly;
  }

  // statusText carries the envelope message, not the HTTP reason, so success is read from the code alone.
  Future<void> _measureRoute(LatLng from, LatLng to) async {
    _distance = -1;
    _duration = -1;
    final Response response = await taxiLocationServiceInterface.getDistanceInMeter(from, to);
    final Map? route = response.statusCode == 200 && response.body is Map ? response.body : null;
    final double? meters = double.tryParse(route?['distanceMeters']?.toString() ?? '');
    final double seconds = double.tryParse((route?['duration']?.toString() ?? '').replaceAll('s', '')) ?? 0;

    if(meters == null) {
      _distance = Geolocator.distanceBetween(from.latitude, from.longitude, to.latitude, to.longitude) / 1000;
    } else {
      _distance = meters / 1000;
      // Only a road distance is remembered, so a failed lookup is tried again next time.
      _measuredFrom = from;
      _measuredTo = to;
    }
    _duration = seconds > 0 ? seconds / 3600 : -1;
    update();
  }

}

// SUMMARY
// Holds the rental trip being set up: driving option, trip type and length, pickup and destination,
// schedule, and the measured route with the distance a one way or round trip is charged for; it can also set a
// booked trip up again for rebooking, remembers each driving option's setup so switching back restores it, puts a search edit back when it is left without updating, and finds the device's own address when location is allowed.
