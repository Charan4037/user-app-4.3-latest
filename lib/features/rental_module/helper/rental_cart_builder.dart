import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart_model.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';

class RentalCartBuilder {
  // The one place that knows what each trip type has to send. CarCart.toJson drops every null, so
  // a type that has no destination simply never carries one.
  static CarCart buildFromTripSetup({
    required VehicleModel vehicle,
    required int quantity,
    required TaxiLocationController locationController,
  }) {
    final String tripType = locationController.tripType;
    final bool isDestinationTrip = TaxiLocationController.destinationTripTypes.contains(tripType);

    return CarCart(
      vehicleId: vehicle.id,
      quantity: quantity,
      drivenBy: locationController.isSelfDrive ? 'self' : 'driver',
      rentalType: tripType,
      pickupTime: DateConverter.formatDate(locationController.finalTripDateTime ?? DateTime.now()),
      pickupLocation: _locationOf(locationController.fromAddress),
      destinationLocation: isDestinationTrip ? _locationOf(locationController.toAddress) : null,
      duration: isDestinationTrip ? null : locationController.tripDuration,
      // The cart and the price helpers have always read estimated_hours in hours, so a day-wise
      // trip still reports its days as hours alongside the new duration field.
      estimatedHour: _estimatedHour(tripType, locationController.tripDuration),
      distance: isDestinationTrip ? locationController.chargedDistance : null,
      destinationTime: tripType == 'one_way' ? locationController.duration : null,
      returnAt: tripType == 'round_way' && locationController.returnTripDateTime != null
          ? DateConverter.formatDate(locationController.returnTripDateTime!) : null,
    );
  }

  // The draft the server already holds, re-sent with a later start. update-user-data replaces the
  // whole row, so every field the type needs has to go back with it — a round trip that loses its
  // return_at, or keeps one before its new start, is refused at booking.
  static CarCart rescheduleFromDraft({required UserData userData, required DateTime pickupTime, DateTime? returnAt}) {
    final String tripType = userData.rentalType ?? '';
    final DateTime? newReturnAt = tripType == 'round_way' ? returnAt ?? returnAfter(userData, pickupTime) : null;

    return CarCart(
      applyMethod: true,
      rentalType: tripType,
      drivenBy: userData.drivenBy,
      pickupTime: DateConverter.formatDate(pickupTime),
      pickupLocation: _draftLocationOf(userData.pickupLocation),
      destinationLocation: _draftLocationOf(userData.destinationLocation),
      duration: userData.duration,
      estimatedHour: tripType == 'hourly' || tripType == 'day_wise'
          ? '${(userData.estimatedHours ?? 0).toInt()}' : null,
      distance: userData.distance,
      destinationTime: userData.destinationTime,
      returnAt: newReturnAt == null ? null : DateConverter.formatDate(newReturnAt),
    );
  }

  // Moving the start forward carries the return with it, so the trip keeps the length it was
  // booked for instead of ending before it begins.
  static DateTime? returnAfter(UserData userData, DateTime pickupTime) {
    if(userData.returnAt == null || userData.pickupTime == null) {
      return null;
    }
    final DateTime bookedReturn = DateConverter.dateTimeStringToDate(userData.returnAt!);
    if(bookedReturn.isAfter(pickupTime)) {
      return bookedReturn;
    }
    return returnKeepingLength(
      bookedStart: DateConverter.dateTimeStringToDate(userData.pickupTime!), bookedReturn: bookedReturn, newStart: pickupTime,
    );
  }

  static DateTime returnKeepingLength({required DateTime bookedStart, required DateTime bookedReturn, required DateTime newStart}) {
    final Duration length = bookedReturn.difference(bookedStart);
    return newStart.add(length > Duration.zero ? length : const Duration(hours: 1));
  }

  static CartLocation? _draftLocationOf(PickupLocation? location) {
    if(location?.lat == null || location?.lng == null) {
      return null;
    }
    return CartLocation(lat: location!.lat, lng: location.lng, locationName: location.locationName);
  }

  static CartLocation? _locationOf(AddressModel? address) {
    if(address?.latitude == null || address?.longitude == null) {
      return null;
    }
    return CartLocation(lat: address!.latitude, lng: address.longitude, locationName: address.address);
  }

  static String? _estimatedHour(String tripType, int duration) {
    if(tripType == 'hourly') {
      return '$duration';
    }
    if(tripType == 'day_wise') {
      return '${duration * 24}';
    }
    return null;
  }
}

// SUMMARY
// Builds the add-to-cart request for a trip the customer has already set up, sending the fields
// each trip type is priced by and leaving out the ones it has no use for.
