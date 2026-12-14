import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/config_model.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/rental_module/common/enums/trip_status_enum.dart';
import 'package:sixam_mart/features/rental_module/common/models/deposit_claim_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/status_tag.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/deliveryman_view.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/deposit_claim_sheet.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/deposit_offline_request_sheet.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/deposit_request_sheet.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/provider_view.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/selected_vehicles_view.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/taxi_payment_bottom_sheet.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/trip_payment_failed_view.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/trip_payment_info_view.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/trip_calculation_view.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/trip_status_view.dart';
import 'package:sixam_mart/features/rental_module/rental_order/widgets/trip_summary_view.dart';
import 'package:sixam_mart/features/rental_module/helper/taxi_price_helper.dart';
import 'package:sixam_mart/features/rental_module/widgets/booking_cancel_bottomsheet.dart';
import 'package:sixam_mart/features/rental_module/widgets/message_to_admin_button.dart';
import 'package:sixam_mart/features/rental_module/widgets/confirm_booking_request_bottom_sheet.dart';
import 'package:sixam_mart/features/rental_module/widgets/review_bottom_sheet.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/distance_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/images.dart';

import '../../../../util/dimensions.dart';
import '../../../../util/styles.dart';

class TaxiOrderDetailsScreen extends StatefulWidget {
  final int tripId;
  final bool? fromCheckout;
  final String? phone;
  const TaxiOrderDetailsScreen({super.key, required this.tripId, this.fromCheckout = false, this.phone});

  @override
  State<TaxiOrderDetailsScreen> createState() => _TaxiOrderDetailsScreenState();
}

class _TaxiOrderDetailsScreenState extends State<TaxiOrderDetailsScreen> {
  bool _additionalNoteExpanded = false;
  final GlobalKey _billingTotalKey = GlobalKey();
  bool _billingTotalInView = false;

  @override
  void initState() {
    super.initState();

    // Opening the screen is a fresh visit, so a failure left over from an earlier
    // one never shows again. Silent: an update() here rebuilds live GetBuilders.
    Get.find<TaxiOrderController>().setFailedPaymentTrip(null, willUpdate: false);

    if(widget.phone == null) {
      Get.find<TaxiOrderController>().getTripDetails(widget.tripId, willUpdate: false);
    }

    if(widget.fromCheckout!) {
      Future.delayed(const Duration(microseconds: 600), () {
        Get.bottomSheet(const ConfirmBookingRequestBottomSheet(isScheduleBooking: false, isBooking: true));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxiOrderController>(
      builder: (taxiOrderController) {
        TripDetailsModel? tripDetailsModel = taxiOrderController.tripDetailsModel;
        bool tripCanceled = tripDetailsModel?.tripStatus == TripStatusEnum.canceled.name;
        bool isSelfDrive = tripDetailsModel?.drivenBy == 'self';
        bool paymentFailed = tripDetailsModel != null && taxiOrderController.failedPaymentTripId == tripDetailsModel.id;
        double discount = 0;
        double couponDiscount = 0;
        double tax = 0;
        double taxPercent = 0;
        bool taxInclude = true;
        double additionalCharge = 0;
        double tripCost = 0;
        double stayCharge = 0;
        double subTotal = 0;
        double total = 0;
        if(tripDetailsModel != null) {
          stayCharge = TaxiPriceHelper.tripStayCharge(tripDetailsModel);
          discount = tripDetailsModel.discountOnTrip??0;
          couponDiscount = tripDetailsModel.couponDiscountAmount??0;
          tax = tripDetailsModel.taxAmount??0;
          taxPercent = tripDetailsModel.taxPercentage??0;
          taxInclude = tripDetailsModel.taxStatus == 'included';
          additionalCharge = tripDetailsModel.additionalCharge??0;
          total = tripDetailsModel.tripAmount??0;
          tripCost = _calculateTripCost(tripDetailsModel.tripDetails);
          subTotal = tripCost - discount - couponDiscount;
        }

        return tripDetailsModel != null ? PopScope(
          canPop: paymentFailed ? false : Navigator.canPop(context),
          onPopInvokedWithResult: (didPop, result) async {
            if(paymentFailed) {
              taxiOrderController.setFailedPaymentTrip(null);
              return;
            }
            if(widget.fromCheckout!) {
              Future.delayed(const Duration(milliseconds: 100) , () {
                Get.offAllNamed(RouteHelper.getInitialRoute());
              });
            } else {
              return;
            }
          },
          child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.surface,
            appBar: CustomAppBar(
              title: 'trip_details'.tr,
              onBackPressed: () {
                // Back out of the failure first; the trip details sit underneath it.
                if(paymentFailed) {
                  taxiOrderController.setFailedPaymentTrip(null);
                } else if(widget.fromCheckout!) {
                  Get.offAllNamed(RouteHelper.getInitialRoute());
                } else {
                  Navigator.pop(context);
                }
              },
              menuWidget: Row(children: [
                _AppBarIconButton(icon: Images.supportIcon, onTap: () => Get.toNamed(RouteHelper.getSupportRoute())),
                const SizedBox(width: Dimensions.paddingSizeSmall),
              ]),
            ),

            body: paymentFailed ? TripPaymentFailedView(tripDetailsModel: tripDetailsModel) : Column(children: [
              Expanded(
                child: NotificationListener<Notification>(
                  onNotification: _onScroll,
                  child: SingleChildScrollView(
                    child: Column(children: [
                      // Status Header Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeLarge),
                        color: Theme.of(context).disabledColor.withValues(alpha: 0.05),
                        child: TripStatusView(tripDetailsModel: tripDetailsModel),
                      ),

                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      // Main Container with rounded top corners
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -4))],
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const SizedBox(height: Dimensions.paddingSizeDefault),

                          // Trip Details Card
                          _TripDetailsCard(tripDetailsModel: tripDetailsModel),
                          const _SectionDivider(),

                          _ExpandableSection(
                            title: 'trip_summary'.tr,
                            initiallyExpanded: true,
                            child: TripSummaryView(tripDetailsModel: tripDetailsModel),
                          ),
                          const SizedBox(height: Dimensions.paddingSizeSmall),

                          // The driver belongs to the trip above, not to a section of their own.
                          if(!tripCanceled && tripDetailsModel.vehicleIdentity != null && tripDetailsModel.vehicleIdentity!.isNotEmpty)
                            DeliverymanView(vehicleIdentity: tripDetailsModel.vehicleIdentity, paymentStatus: tripDetailsModel.paymentStatus),

                          if(tripDetailsModel.tripNote != null) ...[
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                              child: InkWell(
                                onTap: () => setState(() => _additionalNoteExpanded = !_additionalNoteExpanded),
                                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Text('additional_note'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.blueAccent)),
                                  Icon(_additionalNoteExpanded ? Icons.expand_less : Icons.expand_more, color: Colors.blueAccent),
                                ]),
                              ),
                            ),
                            if(_additionalNoteExpanded) ...[
                              const SizedBox(height: Dimensions.paddingSizeSmall),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                                child: Text(tripDetailsModel.tripNote!, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.grey.shade700)),
                              ),
                            ],
                          ],
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          const _SectionDivider(),

                          // Selected Vehicles View (collapsible)
                          if(tripDetailsModel.tripDetails != null && tripDetailsModel.tripDetails!.isNotEmpty)...[
                            const SizedBox(height: Dimensions.paddingSizeSmall),
                            _ExpandableSection(
                              title: 'vehicle_info'.tr,
                              initiallyExpanded: true,
                              child: Column(children: [
                                SelectedVehiclesView(trip: tripDetailsModel),
                                // A self driven trip already shows the provider in its summary, where the car is collected.
                                if(!isSelfDrive && tripDetailsModel.provider != null)...[
                                  const SizedBox(height: Dimensions.paddingSizeSmall),
                                  ProviderView(provider: tripDetailsModel.provider!, tripId: tripDetailsModel.id!),
                                ]
                              ]),
                            ),
                          ],

                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          const _SectionDivider(),

                          _ExpandableSection(
                            title: 'payment_info'.tr,
                            initiallyExpanded: true,
                            child: TripPaymentInfoView(tripDetailsModel: tripDetailsModel),
                          ),

                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          const _SectionDivider(),
                          const SizedBox(height: Dimensions.paddingSizeSmall),

                          // Trip Calculation View
                          // The booked line price holds the stay, so it is lifted out onto its own line.
                          TripCalculationView(
                            totalKey: _billingTotalKey,
                            tripCost: tripCost - stayCharge,
                            stayCharge: stayCharge,
                            discount: discount,
                            couponDiscount: couponDiscount,
                            isProCoupon: tripDetailsModel.isProCoupon,
                            proDiscount: tripDetailsModel.proDiscount ?? 0,
                            subTotal: subTotal,
                            tax: tax,
                            total: total,
                            serviceFee: additionalCharge,
                            fuelCost: tripDetailsModel.charges?.fuelCost ?? 0,
                            tollCost: tripDetailsModel.charges?.tollCost ?? 0,
                            extraTimeCharge: tripDetailsModel.charges?.extraTimeCharge ?? 0,
                            extraTimeMinutes: tripDetailsModel.charges?.extraTimeMinutes ?? 0,
                            taxPercent: taxPercent,
                            taxInclude: taxInclude,
                          ),

                          if(AuthHelper.isLoggedIn()) MessageToAdminButton(tripId: tripDetailsModel.id!),

                          const SizedBox(height: Dimensions.paddingSizeDefault),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),

              Builder(builder: (context) {
                // Cash on a trip holding a deposit only records the method, and the server says so
                // here: the fare stays unpaid until the provider confirms, so asking again would
                // take a second payment.
                final bool awaitingProvider = tripDetailsModel.paymentActionState == 'pending_confirmation';
                final bool showPayNow = (tripDetailsModel.tripStatus == TripStatusEnum.completed.apiValue || tripDetailsModel.tripStatus == TripStatusEnum.paymentFailed.apiValue)
                    && tripDetailsModel.paymentStatus != 'paid' && !awaitingProvider;
                final bool showDepositClaim = isSelfDrive && (tripDetailsModel.deposit?.isClaimable ?? false);
                // A self driven trip still has the customer's deposit until it settles, and that
                // claim owns the button until then — reviewing comes once the money is back.
                final TripDeposit? deposit = tripDetailsModel.deposit;
                final bool nothingHeldBack = !isSelfDrive || deposit == null || deposit.isSettled;
                final bool showReview = nothingHeldBack && tripDetailsModel.tripStatus == TripStatusEnum.completed.name && tripDetailsModel.paymentStatus == 'paid' && _canReview(tripDetailsModel.vehicleIdentity ?? []) && (tripDetailsModel.provider?.reviewSection ?? false) && AuthHelper.isLoggedIn();
                // The platform only lets a trip that is still waiting on its provider be cancelled.
                final bool showCancel = tripDetailsModel.tripStatus == TripStatusEnum.pending.apiValue;
                if (!showPayNow && !showReview && !showDepositClaim && !awaitingProvider && !showCancel) return const SizedBox();
                return Container(
                  color: Theme.of(context).cardColor,
                  child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [
                    if (showPayNow) Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeDefault),
                      child: Column(children: [
                        _fareRow(context, total, taxInclude),
                        CustomButton(
                          buttonText: 'pay_now'.tr,
                          onPressed: () {
                            showModalBottomSheet(
                              isScrollControlled: true,
                              context: context,
                              builder: (BuildContext context) => TaxiPaymentBottomSheet(id: tripDetailsModel.id!, totalPrice: total),
                            ).then((success) {
                              if(success != null && success) {
                                Get.find<TaxiOrderController>().getTripDetails(tripDetailsModel.id!, willUpdate: false);
                              }
                            });
                          },
                        ),
                      ]),
                    ) else if (awaitingProvider) Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeDefault),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                        decoration: BoxDecoration(
                          color: Get.isDarkMode
                              ? Theme.of(context).disabledColor.withValues(alpha: 0.12) : const Color(0xFFEDF2FE),
                          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                        ),
                        child: RichText(text: TextSpan(children: [
                          TextSpan(text: '${'payment_reviewing'.tr} : ', style: robotoBold.copyWith(
                            fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
                          )),
                          TextSpan(text: 'the_trip_shows_paid_once_the_provider_confirms_it'.tr, style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color,
                          )),
                        ])),
                      ),
                    ) else if (showDepositClaim) Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeDefault),
                      child: Column(children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('security_deposit'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
                          Text(
                            PriceConverter.convertPrice(tripDetailsModel.deposit?.amount ?? 0, forTaxi: true),
                            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge), textDirection: TextDirection.ltr,
                          ),
                        ]),
                        const SizedBox(height: Dimensions.paddingSizeSmall),

                        CustomButton(
                          buttonText: 'request_security_deposit'.tr,
                          color: Colors.green,
                          isLoading: taxiOrderController.isLoading,
                          onPressed: () => _openDepositClaimSheet(tripDetailsModel),
                        ),
                      ]),
                    ) else if (showReview) Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeDefault),
                      child: ElevatedButton(
                        onPressed: () {
                          if(tripDetailsModel.vehicleIdentity!.isNotEmpty) {
                            Get.bottomSheet(ReviewBottomSheet(vehicleList: tripDetailsModel.vehicleIdentity!), isScrollControlled: true);
                          } else {
                            showCustomSnackBar('not_found_any_assigned_vehicle'.tr);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          minimumSize: const Size(double.infinity, 45),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusSmall), side: BorderSide(color: Theme.of(context).primaryColor, width: 1.0)),
                        ),
                        child: Text('give_review'.tr, style: robotoBold.copyWith(color: Theme.of(context).cardColor, fontSize: Dimensions.fontSizeLarge)),
                      ),
                    ),

                    if (showCancel) Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeDefault),
                      child: Column(children: [
                        _fareRow(context, total, taxInclude),
                        CustomButton(
                          buttonText: 'cancel_request'.tr,
                          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.10),
                          textColor: Theme.of(context).colorScheme.error,
                          onPressed: () => _openCancelSheet(tripDetailsModel),
                        ),
                      ]),
                    ),
                  ])),
                );
              }),
            ]),
          ),
        ) : const Center(child: CircularProgressIndicator());
      }
    );
  }

  // The bottom bar's fare repeats the billing summary total, so it steps aside while that total is on screen.
  Widget _fareRow(BuildContext context, double total, bool taxInclude) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 250),
      sizeCurve: Curves.easeInOut,
      crossFadeState: _billingTotalInView ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      firstChild: Padding(
        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
        child: Row(children: [
          Text('est_fair'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
          if(taxInclude) Text(' (${'inc_vat_tax'.tr})', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
          const Spacer(),
          Text(PriceConverter.convertPrice(total, forTaxi: true), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge), textDirection: TextDirection.ltr),
        ]),
      ),
      secondChild: const SizedBox(width: double.infinity),
    );
  }

  // Metrics notifications cover the first layout and any resize, such as the billing summary collapsing.
  bool _onScroll(Notification notification) {
    if(notification is ScrollUpdateNotification && notification.depth == 0) {
      _updateBillingTotalInView(notification.metrics);
    } else if(notification is ScrollMetricsNotification && notification.depth == 0) {
      _updateBillingTotalInView(notification.metrics);
    }
    return false;
  }

  void _updateBillingTotalInView(ScrollMetrics metrics) {
    final RenderObject? total = _billingTotalKey.currentContext?.findRenderObject();
    final RenderAbstractViewport? viewport = total == null ? null : RenderAbstractViewport.maybeOf(total);
    final bool inView = viewport != null && metrics.pixels >= viewport.getOffsetToReveal(total!, 1.0).offset;
    if(inView != _billingTotalInView && mounted) {
      setState(() => _billingTotalInView = inView);
    }
  }

  void _openCancelSheet(TripDetailsModel tripDetailsModel) {
    Get.bottomSheet(
      BookingCancelBottomSheet(tripId: tripDetailsModel.id!, onCancelled: () => _refreshAfterCancel(tripDetailsModel.id!)),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }

  // The trip is read again with whatever it was opened with, so a guest's phone number still opens it.
  void _refreshAfterCancel(int tripId) {
    final TaxiOrderController taxiOrderController = Get.find<TaxiOrderController>();
    taxiOrderController.getTripDetails(tripId, phone: widget.phone, willUpdate: false);
    if(AuthHelper.isLoggedIn()) {
      taxiOrderController.getTripList(1);
    }
  }

  void _openDepositClaimSheet(TripDetailsModel tripDetailsModel) {
    Get.bottomSheet(
      DepositClaimSheet(
        deposit: tripDetailsModel.deposit!,
        onConfirmed: (String method) => _claimDeposit(tripDetailsModel, method),
      ),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }

  Future<void> _claimDeposit(TripDetailsModel tripDetailsModel, String method) async {
    // An offline claim names a payout method and fills that method's own fields first; a wallet
    // one has nothing left to ask for and goes straight through.
    if(method == 'offline') {
      Get.bottomSheet(
        DepositOfflineRequestSheet(tripId: tripDetailsModel.id!, amount: tripDetailsModel.deposit?.amount ?? 0),
        backgroundColor: Colors.transparent, isScrollControlled: true,
      );
      return;
    }

    final DepositClaimModel? claim = await Get.find<TaxiOrderController>().claimDeposit(
      tripId: tripDetailsModel.id!, method: method,
    );
    if(claim == null) {
      return;
    }
    Get.bottomSheet(
      DepositRequestSheet(claim: claim),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }

  double _calculateTripCost(List<TripDetails>? tripDetails) {
    double tripCost = 0;
    if(tripDetails != null) {
      for (var trip in tripDetails) {
        tripCost += trip.calculatedPrice??0;
      }
    }
    return tripCost;
  }

  bool _canReview(List<VehicleIdentity> vehicleList) {
    if(AuthHelper.isLoggedIn()) {
      for (int i = 0; i < vehicleList.length; i++) {
        if (vehicleList[i].rating == null) {
          return true;
        }
      }
    }
    return false;
  }
}

class _AppBarIconButton extends StatelessWidget {
  final String icon;
  final VoidCallback onTap;
  const _AppBarIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Image.asset(icon, width: 20, height: 20),
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, color: Theme.of(context).disabledColor.withAlpha(50),
    endIndent: Dimensions.paddingSizeDefault, indent: Dimensions.paddingSizeDefault);
  }
}

class _TripDetailsCard extends StatelessWidget {
  final TripDetailsModel tripDetailsModel;
  const _TripDetailsCard({required this.tripDetailsModel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ID with Copy Icon and Status Badge
        Row(mainAxisAlignment: MainAxisAlignment.start, children: [
          Text('#ID ${tripDetailsModel.id}', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: tripDetailsModel.id.toString()));
              showCustomSnackBar('copied'.tr, isError: false);
            },
            child: Image.asset(Images.copyIcon, width: 18),
          ),

          const SizedBox(width: Dimensions.paddingSizeDefault),
          StatusTag(label: tripDetailsModel.tripStatus!.tr, color: TripStatusEnumColor.of(tripDetailsModel.tripStatus), background: TripStatusEnumColor.backgroundOf(tripDetailsModel.tripStatus)),
        ]),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        // Booking Placed
        if(tripDetailsModel.createdAt != null)
          Text(
            // The server stamps this in UTC; the other trip times are already local.
            '${'booking_placed'.tr}: ${DateConverter.isoStringToDayMonthYearTime(tripDetailsModel.createdAt!)}',
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
          ),

        if(_cancelNote != null) ...[
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
              Text('${'cancellation_note'.tr} :', style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor,
              )),
              Text(_cancelNote!, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, height: 1.3)),
            ]),
          ),
        ],
        // The trip summary below already states the length a self driven trip was booked for.
        if (tripDetailsModel.tripStatus == TripStatusEnum.completed.name && tripDetailsModel.drivenBy != 'self') ...[
          const SizedBox(height: Dimensions.paddingSizeDefault),
          tripDetailsModel.tripType == 'hourly' ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('total_hour'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.6))),
            Text(' - ${tripDetailsModel.estimatedHours}', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.black))
          ]) : tripDetailsModel.tripType == 'day_wise' ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('total'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.6))),
            Text(' - ${((tripDetailsModel.estimatedHours ?? 0) / 24).toStringAsFixed(0)} ${'day'.tr}', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.black))
          ]) : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('total_distance'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.grey.shade600)),
            Text(' - ${tripDetailsModel.distanceLabel ?? '${DistanceConverter.number(_distanceInConfiguredUnit)} $_distanceUnitSuffix'}', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.black))
          ])] ,
        const SizedBox(height: Dimensions.paddingSizeDefault),
      ]),
    );
  }

  // Why the trip stopped, preferring the reason given over merely who stopped it.
  String? get _cancelNote {
    if(tripDetailsModel.tripStatus != TripStatusEnum.canceled.name) {
      return null;
    }
    final String reason = tripDetailsModel.cancellationReason?.trim() ?? '';
    if(reason.isNotEmpty) {
      return reason;
    }
    final String by = tripDetailsModel.canceledBy?.trim() ?? '';
    return by.isEmpty ? null : '${'canceled_by'.tr} ${by.tr}';
  }

  ConfigModel? get _config =>
      Get.isRegistered<SplashController>() ? Get.find<SplashController>().configModel : null;

  String get _distanceUnitSuffix => _config?.distanceUnitSuffix ?? 'km';

  /// The stored trip distance is already expressed in the platform's configured
  /// distance unit, so it is rendered as sent and only the suffix follows the config.
  double get _distanceInConfiguredUnit => tripDetailsModel.distance ?? 0;

}

class _ExpandableSection extends StatefulWidget {
  final String title;
  final Widget child;
  final bool initiallyExpanded;
  const _ExpandableSection({required this.title, required this.child, this.initiallyExpanded = false});

  @override
  State<_ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<_ExpandableSection> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
      child: Column(children: [
        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(widget.title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
              Container(padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall-4),
              decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
              child: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more, color: Theme.of(context).disabledColor)),
            ]),
          ),
        ),
        if(_isExpanded) ...[
          const SizedBox(height: Dimensions.paddingSizeSmall),
          widget.child,
        ],
      ]),
    );
  }
}
// SUMMARY
// Trip details screen for a rental booking. Shows the trip status header, the booking id, the trip
// summary, vehicle info and the fare breakdown, with a Pay Now button for an unpaid trip and a
// review button once it is paid, and a Cancel Request button while the trip is still pending. The bottom bar's
// estimated fare slides away while the billing summary total is on screen. Right after a digital payment comes back as
// failed it shows the rental payment-failed view instead, until the payment settles or the
// customer backs out of it.
