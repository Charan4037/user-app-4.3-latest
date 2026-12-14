import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/enums/data_source_enum.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/models/config_model.dart' show PaymentBody;
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/features/coupon/domain/models/coupon_model.dart' as coupon_lib;
import 'package:sixam_mart/features/coupon/widgets/coupon_card_widget.dart';
import 'package:sixam_mart/features/home/controllers/home_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/pro/controllers/pro_controller.dart';
import 'package:sixam_mart/features/pro/domain/models/pro_active_offer_model.dart';
import 'package:sixam_mart/features/pro/widgets/pro_coupon_benefit_banner_widget.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/profile/domain/models/userinfo_model.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart_model.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/receiver_info.dart';
import 'package:sixam_mart/features/rental_module/rental_checkout_screen/widgets/receiver_info_bottom_sheet.dart';
import 'package:sixam_mart/features/rental_module/rental_checkout_screen/widgets/rental_checkout_vehicle_card.dart';
import 'package:sixam_mart/features/rental_module/widgets/rental_date_time_picker_sheet.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/deposit_payment_sheet.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/extra_discount_view_widget.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/trip_payment_line.dart';
import 'package:sixam_mart/features/rental_module/helper/taxi_price_helper.dart';
import 'package:sixam_mart/features/rental_module/helper/rental_cart_builder.dart';
import 'package:sixam_mart/features/rental_module/home/controllers/taxi_home_controller.dart';
import 'package:sixam_mart/features/rental_module/home/domain/models/vehicle_details_model.dart' show VehicleModel, VehicleOtherCharges;
import 'package:sixam_mart/features/rental_module/necessary_document/controllers/necessary_document_controller.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/domain/models/necessary_document_model.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/screens/edit_necessary_document_screen.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/screens/necessary_document_screen.dart';
import 'package:sixam_mart/features/rental_module/necessary_document/widgets/expired_document_badge.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/controllers/taxi_cart_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_checkout_screen/widgets/checkout_terms_and_condition.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/screens/taxi_payment_screen.dart';
import 'package:sixam_mart/features/rental_module/vendor/controllers/taxi_vendor_controller.dart';
import 'package:sixam_mart/features/rental_module/vendor/screens/provider_detail_screen.dart';
import 'package:sixam_mart/features/rental_module/widgets/bill_details_widget.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/custom_validator.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/distance_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

part 'widgets/checkout_customer_info.dart';
part 'widgets/checkout_trip_summary.dart';
part 'widgets/coupon_bottom_sheet.dart';
part 'widgets/rental_coupon_card.dart';

class RentalCheckoutScreen extends StatefulWidget {
  final String? note;
  const RentalCheckoutScreen({super.key, this.note});

  @override
  State<RentalCheckoutScreen> createState() => _RentalCheckoutScreenState();
}

class _RentalCheckoutScreenState extends State<RentalCheckoutScreen> {
  TextEditingController couponTextController = TextEditingController();

  TextEditingController guestNameTextEditingController = TextEditingController();
  TextEditingController guestNumberTextEditingController = TextEditingController();
  TextEditingController guestEmailController = TextEditingController();
  FocusNode guestNameNode = FocusNode();
  FocusNode guestNumberNode = FocusNode();
  FocusNode guestEmailNode = FocusNode();
  String? countryDialCode = CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).dialCode ?? Get.find<LocalizationController>().locale.countryCode;
  double? _payableAmount = 0;
  bool _isCashBackSnackBarShown = false;
  // Which gateway the self driven deposit is paid through, settled on its own call once the trip
  // is booked.
  PaymentBody? _depositMethod;

  // A gateway with no key cannot be sent to the payment endpoint, so it does not count as chosen.
  String? get _depositGateway => _depositMethod?.getWay;

  // A trip already placed whose deposit did not go through. Confirming again settles that one
  // instead of booking a second trip for the same cart.
  int? _pendingDepositTripId;

  // Who will receive the trip when that is not the account holder; null books the trip for the account itself.
  ReceiverInfo? _receiver;

  final GlobalKey _startPassedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Get.find<ProController>().getProActiveOffer(moduleType: Get.find<SplashController>().module?.moduleType);

    if(AuthHelper.isLoggedIn()) {
      final UserInfoModel? user = Get.find<ProfileController>().userInfoModel;
      guestNameTextEditingController.text = '${user?.fName ?? ''} ${user?.lName ?? ''}'.trim();
      guestNumberTextEditingController.text = user?.phone ?? '';

      if(Get.find<TaxiLocationController>().isSelfDrive) {
        Get.find<NecessaryDocumentController>().getNecessaryDocument();
      }
    }
  }

  // Rental has no delivery fee, so the Pro discount applies on the trip subtotal.
  double _calculateProDiscount(double amount, ProActiveBenefit? benefit) {
    if (benefit == null || benefit.type != ProBenefitType.discount || amount <= 0) return 0;
    final bool meetsMinOrder = benefit.minOrderStatus != true || amount >= (benefit.minOrderAmount ?? 0);
    if (!meetsMinOrder) return 0;
    double proDiscount = amount * ((benefit.percentage ?? 0) / 100);
    if (benefit.maxAmount != null && benefit.maxAmount! > 0 && proDiscount > benefit.maxAmount!) {
      proDiscount = benefit.maxAmount!;
    }
    if (proDiscount > amount) proDiscount = amount;
    return PriceConverter.toFixed(proDiscount);
  }

  @override
  void dispose() {
    couponTextController.dispose();
    guestNameTextEditingController.dispose();
    guestNumberTextEditingController.dispose();
    guestEmailController.dispose();
    guestNameNode.dispose();
    guestNumberNode.dispose();
    guestEmailNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'checkout'.tr),
      body: GetBuilder<TaxiCartController>(builder: (taxiCartController) {
        return GetBuilder<TaxiLocationController>(builder: (taxiLocationController) {

          String rentalType = taxiCartController.carCartModel!.userData!.rentalType!;

          int providerId = taxiCartController.cartList[0].provider!.id!;
          String schedule = taxiCartController.carCartModel!.userData!.pickupTime!;

          DateTime selectedTime = DateConverter.dateTimeStringToDate(schedule);
          String scheduleTime = DateConverter.formatDate(selectedTime);

          if(!DateConverter.isAfterCurrentDateTime(selectedTime)) {
            selectedTime = DateTime.now();
            scheduleTime = DateConverter.formatDate(DateTime.now());
          }
          bool isScheduled = _mustSchedule(selectedTime);

          final fare = TaxiPriceHelper.cartFare(
            taxiCartController.cartList, taxiCartController.carCartModel!.userData!, isSelfDrive: _isSelfDrive(taxiCartController),
          );
          double tripCost = fare.cost;
          double extraDiscount = TaxiPriceHelper.getExtraDiscountPrice(fare.providerDiscount, fare.vehicleDiscount);
          double tripDiscount = TaxiPriceHelper.getDiscountPrice(fare.providerDiscount, fare.vehicleDiscount, tripCost);
          // Shown on its own line, so the trip cost is the rate times the distance alone.
          final double stayCharge = TaxiPriceHelper.stayCharge(taxiCartController.cartList, taxiCartController.carCartModel!.userData!);

          double couponDiscount = taxiCartController.couponDiscount;
          double subtotal = tripCost - tripDiscount - couponDiscount;

          if(taxiCartController.isFirstTime){
            taxiCartController.getTripTax(tripAmount: subtotal, tripType: rentalType, providerId: providerId, couponCode: '', scheduleTime: scheduleTime, isSchedule: isScheduled);
          }

          final ProActiveBenefit? proBenefit = Get.find<ProController>().activeOfferModel?.benefit;
          final bool isPro = AuthHelper.isLoggedIn() && (Get.find<ProfileController>().userInfoModel?.proStatus ?? false);
          double proDiscount = isPro ? _calculateProDiscount(subtotal, proBenefit) : 0;

          double serviceFee = Get.find<SplashController>().configModel!.additionCharge??0;
          double total = subtotal + ((taxiCartController.taxIncluded == 1) ? 0 : taxiCartController.tripTax!) + serviceFee - proDiscount;

          if(!_isCashBackSnackBarShown && total > 0 && AuthHelper.isLoggedIn()) {
            _isCashBackSnackBarShown = true;
            _payableAmount = total;
            showCashBackSnackBar();
          }

          return Column(children: [
            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault, 0,
              ),
              child: Column(children: [

                _CheckoutCard(title: 'vehicle_info'.tr, child: ListView.separated(
                  itemCount: taxiCartController.cartList.length,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  separatorBuilder: (_, _) => Divider(height: 24, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
                  itemBuilder: (_, int index) => RentalCheckoutVehicleCard(
                    cart: taxiCartController.cartList[index], userData: taxiCartController.carCartModel!.userData!,
                    isSelfDrive: _isSelfDrive(taxiCartController),
                  ),
                )),

                _CheckoutTripSummary(
                  userData: taxiCartController.carCartModel!.userData!,
                  cart: taxiCartController.cartList[0],
                  charges: taxiCartController.carCartModel!.charges,
                  // A trip already placed and waiting on its deposit keeps the time it was booked for.
                  startPassed: _pendingDepositTripId == null && DateConverter.hasStartPassed(DateConverter.dateTimeStringToDate(schedule)),
                  startPassedKey: _startPassedKey,
                  onEditTime: () => _editStartTime(taxiCartController, taxiCartController.carCartModel!.userData!, providerId),
                ),

                _CheckoutCustomerInfo(
                  nameController: guestNameTextEditingController,
                  phoneController: guestNumberTextEditingController,
                  emailController: guestEmailController,
                  nameNode: guestNameNode, phoneNode: guestNumberNode, emailNode: guestEmailNode,
                  onCountryChanged: (CountryCode countryCode) => countryDialCode = countryCode.dialCode,
                  isSelfDrive: _isSelfDrive(taxiCartController),
                  receiver: _receiver, onEditReceiver: _editReceiver,
                ),

                _paymentInfoCard(context, total, _securityDeposit(taxiCartController)),

                if(AuthHelper.isLoggedIn())
                  _RentalCouponCard(
                    taxiCartController: taxiCartController, couponTextController: couponTextController,
                    subtotal: subtotal, providerId: providerId, rentalType: rentalType,
                    scheduleTime: scheduleTime, isScheduled: isScheduled,
                  ),

                ProCouponBenefitBanner(couponApplied: couponDiscount > 0),

                BillDetailsWidget(
                  tripCost: tripCost - stayCharge, stayCharge: stayCharge, tripDiscountCost: tripDiscount, couponDiscountCost: couponDiscount,
                  vat: taxiCartController.tripTax!, serviceFee: serviceFee, total: total,
                  taxInclude: (taxiCartController.taxIncluded == 1), taxPercent: taxiCartController.cartList[0].provider!.tax,
                  proDiscount: proDiscount, couponType: taxiCartController.couponType,
                  securityDeposit: _securityDeposit(taxiCartController),
                ),

                Container(
                  height: 65,
                  margin: const EdgeInsets.only(top: Dimensions.paddingSizeLarge, bottom: Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration(
                    color: Get.isDarkMode ? Theme.of(context).cardColor : const Color(0XFFFFFBEB),
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        Text('by_placing_the_booking_you_are_agreed_to_the'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),

                        InkWell(
                          onTap: () => Get.bottomSheet(
                            const CheckoutTermsAndCondition(),
                            backgroundColor: Colors.transparent, isScrollControlled: true,
                          ),
                          child: Text('terms_and_conditions'.tr, style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            decoration: TextDecoration.underline,
                            decorationColor: Theme.of(context).textTheme.bodyLarge?.color,
                            decorationThickness: 1.5,
                            height: 1.5,
                          )),
                        ),
                      ]),
                    ]),
                  ),
                ),
              ]),
            )),

            ExtraDiscountViewWidget(extraDiscount: extraDiscount),

            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [BoxShadow(color: Theme.of(context).disabledColor.withValues(alpha: 0.2), blurRadius: 10)],
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall,
              ),
              child: SafeArea(top: false, child: Column(children: [

                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(
                    // The note follows what get-tax reported (tax_included); until it answers, nothing is claimed.
                    taxiCartController.taxIncluded == 1 ? '${'total'.tr} ${'inc_vat_tax'.tr}' : 'total'.tr,
                    style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                  ),

                  Row(children: [
                    // What the trip would have cost before anything came off it.
                    if(tripDiscount + couponDiscount + proDiscount > 0) ...[
                      Text(
                        PriceConverter.convertPrice(total + tripDiscount + couponDiscount + proDiscount),
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: Theme.of(context).disabledColor,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: Theme.of(context).disabledColor,
                        ),
                      ),
                      const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                    ],

                    Text(PriceConverter.convertPrice(total), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
                  ]),
                ]),
                const SizedBox(height: Dimensions.paddingSizeSmall),

                CustomButton(
                  buttonText: 'confirm_booking'.tr,
                  radius: Dimensions.radiusDefault,
                  isLoading: taxiCartController.isLoading,
                  onPressed: () => _confirmBooking(taxiCartController, total, rentalType, providerId, schedule),
                ),
              ])),
            ),

          ]);
        });
      }),
    );
  }

  // The fare is settled after the trip; the deposit is separate and never part of that total.
  Widget _paymentInfoCard(BuildContext context, double total, double deposit) {
    // With nothing to set aside there is only one line, so it needs no section label to tell it
    // apart from a second one.
    if(deposit <= 0) {
      return _CheckoutCard(
        title: 'payment_method'.tr,
        subtitle: 'add_at_least_one_option_to_pay_your_order'.tr,
        child: Row(children: [
          Icon(Icons.payments_outlined, size: 22, color: Theme.of(context).disabledColor),
          const SizedBox(width: Dimensions.paddingSizeDefault),

          Expanded(child: Text('pay_after_trip'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge))),

          Text(PriceConverter.convertPrice(total), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
        ]),
      );
    }

    return _CheckoutCard(title: 'payment_info'.tr, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      TripPaymentLine(label: 'trip_cost'.tr, icon: Images.moneyBillWave, method: 'cash_after_trip'.tr, amount: total),

      if(deposit > 0) ...[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
          child: Divider(height: 1, thickness: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
        ),

        TripPaymentLine(
          label: 'security_deposit'.tr, icon: Images.walletMoney,
          method: _depositMethod?.getWayTitle ?? 'digital_gateway'.tr, amount: deposit,
          trailing: CustomInkWell(
            onTap: _openDepositPaymentSheet,
            radius: Dimensions.radiusSmall,
            padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
            child: const Icon(Icons.mode_edit_outline_outlined, size: 24, color: Colors.blue),
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            color: Get.isDarkMode ? Theme.of(context).disabledColor.withValues(alpha: 0.12) : const Color(0xFFEDF2FE),
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          ),
          child: RichText(text: TextSpan(children: [
            TextSpan(text: '${'must_pay'.tr} ', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.blue)),
            TextSpan(text: PriceConverter.convertPrice(deposit), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.blue)),
            TextSpan(text: ' ${'security_deposit_for_self_driven'.tr}', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.blue)),
          ])),
        ),
      ],
    ]));
  }

  // The cart says which flow was booked; before it echoes one, the trip the customer set up does.
  // A start within the instant window is the trip leaving now, whatever its type; only a start
  // the customer actually pushed out is a scheduled one.
  bool _mustSchedule(DateTime selectedTime) {
    return !DateConverter.isWithinInstantWindow(selectedTime);
  }

  bool _isSelfDrive(TaxiCartController taxiCartController) {
    final String? drivenBy = taxiCartController.carCartModel?.userData?.drivenBy;
    return drivenBy == null ? Get.find<TaxiLocationController>().isSelfDrive : drivenBy == 'self';
  }

  // The deposit is held per vehicle on a self driven trip, and is never part of the trip total.
  double _securityDeposit(TaxiCartController taxiCartController) {
    if(!_isSelfDrive(taxiCartController)) {
      return 0;
    }

    // The cart prices the deposit itself, so its total is the one that is due; the per vehicle
    // charges are only added up when the backend answered without a charges block.
    final double? fromCart = taxiCartController.carCartModel?.charges?.securityDeposit;
    if(fromCart != null) {
      return fromCart;
    }

    double deposit = 0;
    for(final Carts cart in taxiCartController.cartList) {
      final VehicleOtherCharges? charges = _chargesOf(cart);
      if((charges?.securityDepositStatus ?? false) && (charges?.securityDeposit ?? 0) > 0) {
        deposit += charges!.securityDeposit! * (cart.quantity ?? 1);
      }
    }
    return deposit;
  }

  // A cart line carries a trimmed vehicle, so its other_charges can be missing; the details
  // response the customer just booked from is the one that reliably has them.
  VehicleOtherCharges? _chargesOf(Carts cart) {
    final VehicleOtherCharges? fromCart = cart.vehicle?.otherCharges;
    if(fromCart != null) {
      return fromCart;
    }
    final VehicleModel? details = Get.find<TaxiHomeController>().vehicleDetailsModel;
    return details?.id == cart.vehicleId ? details?.otherCharges : null;
  }

  void _openDepositPaymentSheet() {
    Get.bottomSheet(
      DepositPaymentSheet(
        selected: _depositMethod,
        onSelected: (PaymentBody method) => setState(() => _depositMethod = method),
      ),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }

  // Runs between the booking and its trip screen: the deposit is paid against a trip, so there is
  // nothing to pay it on until the booking has gone through.
  Future<bool> _payDeposit(int tripId) async {
    final String? gatewayUrl = await Get.find<TaxiOrderController>().getDepositPaymentUrl(
      tripId: tripId, gateway: _depositGateway!,
    );
    // Only the gateway's own answer counts as paid; backing out of it is not one.
    final bool paid = gatewayUrl != null
        && await Get.to(() => TaxiPaymentScreen(paymentUrl: gatewayUrl, orderId: tripId, isDeposit: true)) == true;

    _pendingDepositTripId = paid ? null : tripId;
    return paid;
  }

  void _editReceiver() {
    Get.bottomSheet(
      ReceiverInfoBottomSheet(
        account: ReceiverInfo(
          name: guestNameTextEditingController.text.trim(), phone: guestNumberTextEditingController.text.trim(),
          email: Get.find<ProfileController>().userInfoModel?.email?.trim() ?? '',
        ),
        current: _receiver,
        onSaved: (ReceiverInfo? receiver) => setState(() => _receiver = receiver),
      ),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }

  // Confirm sits below the fold, so the warning it points at is brought into view once it has been drawn.
  void _scrollToStartNotice() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? noticeContext = _startPassedKey.currentContext;
      if(noticeContext != null) {
        Scrollable.ensureVisible(noticeContext, alignment: 0.3, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
      }
    });
  }

  Future<void> _editStartTime(TaxiCartController taxiCartController, UserData userData, int providerId) async {
    await Get.bottomSheet(
      RentalDateTimePickerSheet(
        fromCart: true, userData: userData, isRoundTrip: userData.rentalType == 'round_way',
        instantStartOnly: !Get.find<TaxiVendorController>().isScheduleAllowed(providerId),
      ),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
    // The start decides which days a round trip stays and what tax applies, so the cart is read
    // again first and tax is asked for against it.
    await taxiCartController.getCarCartList();
    taxiCartController.updateFirstTime();
  }

  Future<void> _confirmBooking(TaxiCartController taxiCartController, double total, String rentalType, int providerId, String schedule) async {
    // A guest types a national number beside a country picker; a signed-in customer's number is
    // already whole, so prefixing the dial code would corrupt it.
    final bool isGuest = AuthHelper.isGuestLoggedIn();
    String numberWithCountryCode = isGuest
        ? countryDialCode! + guestNumberTextEditingController.text : guestNumberTextEditingController.text;
    PhoneValid phoneValid = await CustomValidator.isPhoneValid(numberWithCountryCode);
    if(isGuest) {
      numberWithCountryCode = phoneValid.phone;
    }

    if(AuthHelper.isGuestLoggedIn() && guestNameTextEditingController.text.isEmpty) {
      guestNameNode.requestFocus();
      showCustomSnackBar('please_enter_contact_person_name'.tr);
      return;
    }
    if(AuthHelper.isGuestLoggedIn() && guestNumberTextEditingController.text.isEmpty) {
      guestNumberNode.requestFocus();
      showCustomSnackBar('please_enter_contact_person_number'.tr);
      return;
    }
    if(AuthHelper.isGuestLoggedIn() && !phoneValid.isValid) {
      showCustomSnackBar('invalid_phone_number'.tr);
      return;
    }
    if(AuthHelper.isGuestLoggedIn() && guestEmailController.text.isEmpty) {
      guestEmailNode.requestFocus();
      showCustomSnackBar('please_enter_contact_person_email'.tr);
      return;
    }

    // A deposit has to be paid through a gateway, so the booking cannot start until one is chosen.
    final double deposit = _securityDeposit(taxiCartController);
    if(deposit > 0 && _depositGateway == null) {
      showCustomSnackBar('please_select_the_security_deposit_payment_method'.tr);
      _openDepositPaymentSheet();
      return;
    }

    // The trip is already placed and only its deposit is outstanding, so this settles that rather
    // than booking the same cart a second time.
    final int? pendingTripId = _pendingDepositTripId;
    if(pendingTripId != null) {
      if(await _payDeposit(pendingTripId)) {
        await taxiCartController.openBookedTrip(pendingTripId);
      }
      return;
    }

    DateTime selectedTime = DateConverter.dateTimeStringToDate(schedule);
    if(DateConverter.hasStartPassed(selectedTime)) {
      showCustomSnackBar('trip_start_time_has_passed_please_choose_new_time'.tr);
      // Rebuilds the screen, so the notice and its Edit button show under the time and date.
      if(mounted) {
        setState(() {});
        _scrollToStartNotice();
      }
      return;
    }

    if(_isSelfDrive(taxiCartController) && AuthHelper.isLoggedIn() && !await _documentsReady()) {
      return;
    }

    String scheduleTime = DateConverter.formatDate(selectedTime);
    if(!DateConverter.isAfterCurrentDateTime(selectedTime)) {
      selectedTime = DateTime.now();
      scheduleTime = DateConverter.formatDate(selectedTime);
      // The trip is validated and priced against the draft, so a start moved on here has to move
      // there too — a round trip left with its old return is refused for returning before it starts.
      final UserData userData = taxiCartController.carCartModel!.userData!;
      final bool synced = await taxiCartController.updateUserData(
        cart: RentalCartBuilder.rescheduleFromDraft(userData: userData, pickupTime: selectedTime),
        userId: userData.id!,
      );
      if(!synced) {
        return;
      }
      // update-user-data leaves the held model behind, and booking sends its draft_version.
      await taxiCartController.getCarCartList();
    }

    taxiCartController.tripBook(
      tripAmount: total, tripType: rentalType, providerId: providerId, note: widget.note ?? '',
      guestName: isGuest ? guestNameTextEditingController.text : null,
      guestPhone: isGuest ? numberWithCountryCode : null,
      guestEmail: guestEmailController.text, receiverInfo: isGuest ? null : _receiver, couponCode: taxiCartController.couponCode,
      scheduleTime: scheduleTime, isSchedule: _mustSchedule(selectedTime),
      settleDeposit: deposit > 0 ? _payDeposit : null,
    );
  }

  // Read again here, since the customer may have fixed them on another screen a moment ago. An answer that
  // cannot be had leaves the call to the booking itself, which refuses a trip with unusable documents anyway.
  Future<bool> _documentsReady() async {
    final NecessaryDocumentController documentController = Get.find<NecessaryDocumentController>();
    await documentController.getNecessaryDocument();

    final NecessaryDocumentModel? document = documentController.document;
    if(document == null || document.ready) {
      return true;
    }
    showCustomSnackBar('documents_need_attention'.tr);
    await Get.to(() => document.documents.isEmpty ? const EditNecessaryDocumentScreen() : const NecessaryDocumentScreen());
    documentController.getNecessaryDocument();
    return false;
  }

  Future<void> showCashBackSnackBar() async {
    await Get.find<HomeController>().getCashBackData(_payableAmount!);
    double? cashBackAmount = Get.find<HomeController>().cashBackData?.cashbackAmount ?? 0;
    String? cashBackType = Get.find<HomeController>().cashBackData?.cashbackType ?? '';
    String text = '${'you_will_get'.tr} ${cashBackType == 'amount' ? PriceConverter.convertPrice(cashBackAmount) : '${cashBackAmount.toStringAsFixed(0)}%'} ${'cash_back_after_completing_order'.tr}';
    if(cashBackAmount > 0) {
      showCustomSnackBar(text, isError: false);
    }
  }
}
// SUMMARY
// The rental checkout page. Shows the vehicle, the trip the customer set up, their contact details
// and documents, the payment info and the billing summary, and books the trip — collecting the self
// driven security deposit through the chosen gateway before the booked trip opens.
