import 'package:get/get.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart' show TripDetails, TripDetailsModel;
import 'package:sixam_mart/features/rental_module/home/controllers/taxi_home_controller.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart' show FlowPricing, TripTypePrice, VehicleModel;
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';

class TaxiPriceHelper {

  // What a vehicle starts from when no trip has been chosen: the server's start_from, which already counts every trip
  // type and driving option, else the cheapest flat rate it lists.
  static ({double price, double original}) startFare(VehicleModel vehicle) {
    final List<double> rates = [vehicle.hourlyPrice ?? 0, vehicle.distancePrice ?? 0, vehicle.dayWisePrice ?? 0]
        .where((double rate) => rate > 0).toList()..sort();
    final double price = vehicle.startFrom ?? (rates.isEmpty ? 0 : rates.first);
    return (price: price, original: vehicle.startFromOriginal ?? price);
  }

  static ({double cost, double discount}) vehicleFare({
    required VehicleModel vehicle, required bool isSelfDrive, required String tripType,
    required double units, int stayDays = 0,
  }) {
    final FlowPricing? flow = vehicle.pricing?.of(isSelfDrive);
    final double rate = flow?.rateOf(tripType)?.price ?? 0;
    final double stayCharge = tripType == 'round_way' ? (vehicle.roundWayStayCharge ?? 0) * stayDays : 0;
    final double cost = rate * units + stayCharge;

    // The flow discount is taken off the fare and the stay together, never past the cost itself.
    final double discount = flow?.discount == null || flow?.discountType == null
        ? 0 : PriceConverter.calculation(cost, flow!.discount, flow.discountType!, 1);
    return (cost: cost, discount: discount > cost ? cost : discount);
  }

  static ({double cost, double vehicleDiscount, double providerDiscount}) cartFare(
    List<Carts> cartList, UserData userData, {required bool isSelfDrive}) {
    double cost = 0;
    double vehicleDiscount = 0;
    for (Carts cart in cartList) {
      final fare = lineFare(cart, userData, isSelfDrive: isSelfDrive);
      cost += fare.cost;
      vehicleDiscount += fare.discount;
    }

    return (cost: cost, vehicleDiscount: vehicleDiscount, providerDiscount: _providerDiscount(cartList, cost));
  }

  // One cart line for every unit booked. The cart's vehicle carries no rates, so the server's line
  // price is taken as the discounted fare and the flow discount is added back to show what it saved.
  static ({double cost, double discount}) lineFare(Carts cart, UserData userData, {required bool isSelfDrive}) {
    final VehicleModel? vehicle = cart.vehicle;
    final int quantity = cart.quantity ?? 1;
    if(vehicle == null) {
      return (cost: 0, discount: 0);
    }

    final double? discountedPrice = cart.price;
    if(discountedPrice == null) {
      final fare = vehicleFare(
        vehicle: vehicle, isSelfDrive: isSelfDrive, tripType: userData.rentalType ?? '',
        units: chargedUnits(userData), stayDays: stayDaysOf(userData),
      );
      return (cost: fare.cost * quantity, discount: fare.discount * quantity);
    }

    final String? discountType = isSelfDrive ? vehicle.selfDiscountType : vehicle.driverDiscountType;
    final double discount = (isSelfDrive ? vehicle.selfDiscount : vehicle.driverDiscount) ?? 0;
    double saved = 0;
    if(discountType == 'percent' && discount > 0 && discount < 100) {
      saved = discountedPrice * discount / (100 - discount);
    } else if((discountType == 'amount' || discountType == 'fixed') && discount > 0) {
      saved = discount * quantity;
    }
    return (cost: discountedPrice + saved, discount: saved);
  }

  // What one hour, day, month or distance unit of the vehicle costs, before and after its discount.
  static ({double price, double discountedPrice}) unitRate(Carts cart, UserData userData, {required bool isSelfDrive}) {
    final TripTypePrice? quoted = _ratedVehicleOf(cart)?.pricing?.of(isSelfDrive)?.rateOf(userData.rentalType);
    if(quoted?.price != null) {
      return (price: quoted!.price!, discountedPrice: quoted.discountedPrice ?? quoted.price!);
    }

    // Derived from the line total only when no rate was sent; it drifts on minimum fares and unit mismatches.
    final double units = chargedUnits(userData);
    final int quantity = cart.quantity ?? 1;
    if(units <= 0 || quantity <= 0) {
      return (price: 0, discountedPrice: 0);
    }
    final fare = lineFare(cart, userData, isSelfDrive: isSelfDrive);
    final double stayCharge = userData.rentalType == 'round_way' ? (cart.vehicle?.roundWayStayCharge ?? 0) * stayDaysOf(userData) : 0;
    final double price = (fare.cost / quantity - stayCharge) / units;
    final double paidShare = fare.cost > 0 ? (fare.cost - fare.discount) / fare.cost : 1;
    return (price: price, discountedPrice: price * paidShare);
  }

  // The cart's vehicle may come without its rates; the copy the details page loaded has them.
  static VehicleModel? _ratedVehicleOf(Carts cart) {
    if(cart.vehicle?.pricing != null) {
      return cart.vehicle;
    }
    final VehicleModel? details = Get.find<TaxiHomeController>().vehicleDetailsModel;
    return details != null && details.id == cart.vehicleId ? details : null;
  }

  // The round trip's waiting days for every vehicle booked; the server's line price already holds it.
  static double stayCharge(List<Carts> cartList, UserData userData) {
    final int stayDays = stayDaysOf(userData);
    if(stayDays <= 0) {
      return 0;
    }
    double charge = 0;
    for (Carts cart in cartList) {
      charge += (cart.vehicle?.roundWayStayCharge ?? 0) * stayDays * (cart.quantity ?? 1);
    }
    return charge;
  }

  // The same stay charge on a booked trip, read off the vehicle as it was when booked.
  static double tripStayCharge(TripDetailsModel trip) {
    if(trip.tripType != 'round_way' || trip.scheduleAt == null || trip.returnAt == null) {
      return 0;
    }
    final int stayDays = stayDaysBetween(DateConverter.dateTimeStringToDate(trip.scheduleAt!), DateConverter.dateTimeStringToDate(trip.returnAt!));
    double charge = 0;
    for (TripDetails line in trip.tripDetails ?? <TripDetails>[]) {
      charge += (line.vehicleDetails?.roundWayStayCharge ?? 0) * stayDays * (line.quantity ?? 1);
    }
    return charge;
  }

  static int stayDaysOf(UserData userData) {
    if(userData.rentalType != 'round_way' || userData.pickupTime == null || userData.returnAt == null) {
      return 0;
    }
    return stayDaysBetween(DateConverter.dateTimeStringToDate(userData.pickupTime!), DateConverter.dateTimeStringToDate(userData.returnAt!));
  }

  // Hours, days or months on a time trip; on a one way or round trip, the distance the cart holds,
  // which for a round trip already counts the route both ways.
  static double chargedUnits(UserData userData) {
    switch(userData.rentalType) {
      case 'hourly':
        return userData.duration?.toDouble() ?? userData.estimatedHours ?? 1;
      case 'day_wise':
        return userData.duration?.toDouble() ?? (userData.estimatedHours ?? 24) / 24;
      case 'monthly':
        return userData.duration?.toDouble() ?? 1;
      default:
        return userData.distance ?? 0;
    }
  }

  // What the rate a trip type is charged at is quoted per: a length of time, or a distance.
  static String fareUnitOf(String? tripType) {
    switch(tripType) {
      case 'hourly':
        return 'hour'.tr;
      case 'day_wise':
        return 'day'.tr;
      case 'monthly':
        return 'month'.tr;
      default:
        return Get.find<SplashController>().configModel?.distanceUnitSuffix ?? 'km';
    }
  }

  // The same units chargedUnits counts, read off a trip that is already booked.
  static double tripUnits(TripDetailsModel trip) {
    final double hours = trip.estimatedHours ?? 0;
    switch(trip.tripType) {
      case 'hourly':
        return trip.duration?.toDouble() ?? hours;
      case 'day_wise':
        return trip.duration?.toDouble() ?? hours / 24;
      case 'monthly':
        return trip.duration?.toDouble() ?? 1;
      default:
        return trip.distance ?? 0;
    }
  }

  // The booked line price covers every unit of every vehicle on it, so the rate it was taken at is
  // what one unit of one vehicle came to.
  static double tripUnitRate(TripDetails line, TripDetailsModel trip) {
    // The booked price also carries the round trip stay charge, so the listed rate for this rent type wins.
    final double? listedRate = line.vehicleDetails?.prices
        ?.where((price) => price.tripType == trip.tripType && price.drivenBy == trip.drivenBy).firstOrNull?.price;
    if(listedRate != null) {
      return listedRate;
    }
    final double units = tripUnits(trip);
    final int quantity = line.quantity ?? 1;
    if(units <= 0 || quantity <= 0) {
      return 0;
    }
    return (line.calculatedPrice ?? 0) / (units * quantity);
  }

  // Calendar days between leaving and coming back, so a same-day return has no stay.
  static int stayDaysBetween(DateTime start, DateTime? end) {
    if(end == null) {
      return 0;
    }
    final int days = DateTime(end.year, end.month, end.day).difference(DateTime(start.year, start.month, start.day)).inDays;
    return days > 0 ? days : 0;
  }

  static double _providerDiscount(List<Carts> cartList, double tripCost) {
    final Discount? discount = cartList.isEmpty ? null : cartList.first.provider?.discount;
    if(discount == null || discount.discount == null || discount.discountType == null || (discount.minPurchase ?? 0) > tripCost) {
      return 0;
    }
    final double amount = PriceConverter.calculation(tripCost, discount.discount, discount.discountType!, 1);
    final double maxDiscount = discount.maxDiscount ?? 0;
    return maxDiscount > 0 && amount > maxDiscount ? maxDiscount : amount;
  }

  static double getDiscountPrice(double providerDiscountPrice, double productDiscountPrice, double totalPrice) {
    double discountPrice = 0;
    if(providerDiscountPrice > productDiscountPrice) {
      discountPrice = providerDiscountPrice;
    } else if(productDiscountPrice > providerDiscountPrice) {
      discountPrice = productDiscountPrice;
    } else {
      discountPrice = productDiscountPrice;
    }
    return discountPrice > totalPrice ? totalPrice : discountPrice;
  }

  static double getExtraDiscountPrice(double providerDiscountPrice, double productDiscountPrice) {
    double extraDiscount = 0;
    if(providerDiscountPrice > productDiscountPrice) {
      extraDiscount = providerDiscountPrice - productDiscountPrice;
    } else if(productDiscountPrice > providerDiscountPrice) {
      extraDiscount = 0;
    } else {
      extraDiscount = 0;
    }
    return extraDiscount;
  }

}

// SUMMARY
// Rental fare rules shared by the vehicle details page, checkout and a booked trip: what a vehicle
// costs for a trip in its driving option (rate × hours, days, months or distance, plus the round-trip
// stay charge), the flow and provider discounts on it, the larger of the two that applies, and the
// units and per-unit rate a trip type is quoted in.
