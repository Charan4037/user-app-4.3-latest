import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/rental_module/custom/custom_icon.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/controllers/taxi_cart_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart.dart';
import 'package:sixam_mart/features/rental_module/rental_cart_screen/domain/models/car_cart_model.dart';
import 'package:sixam_mart/features/rental_module/rental_location_screen/controller/taxi_location_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:sixam_mart/features/rental_module/helper/rental_cart_builder.dart';

part 'time_picker_spinner.dart';
part 'time_sec_of_date_time_picker_sheet.dart';

class RentalDateTimePickerSheet extends StatefulWidget {
  final bool? fromCart;
  final UserData? userData;
  // A round trip is booked between two moments, so the sheet asks for a range and two times.
  final bool isRoundTrip;
  // A provider that takes no scheduled trips: the trip leaves now and only the return is picked.
  final bool instantStartOnly;
  const RentalDateTimePickerSheet({super.key, this.fromCart, this.userData, this.isRoundTrip = false, this.instantStartOnly = false});

  @override
  State<RentalDateTimePickerSheet> createState() => _RentalDateTimePickerSheetState();
}

class _RentalDateTimePickerSheetState extends State<RentalDateTimePickerSheet> {

  DateTime? selectTripDate;
  DateTime? selectTripTime;
  DateTime? selectReturnDate;
  DateTime? selectReturnTime;
  // A round trip mounts two wheel groups at once; each reports its own settle state so one
  // wheel's race with the other can never leave the button stuck disabled.
  bool _startWheelSettled = true;
  bool _returnWheelSettled = true;
  bool get canUpdate => _startWheelSettled && _returnWheelSettled;
  bool get _startLocked => widget.isRoundTrip && widget.instantStartOnly;

  // Hour, day and month trips are booked for a length of time rather than to a place. A provider
  // that takes no scheduled trip can still take one of those, but only starting now.
  bool get _instantOnlyDuration => widget.instantStartOnly
      && !TaxiLocationController.destinationTripTypes.contains(Get.find<TaxiLocationController>().tripType);

  @override
  void initState() {
    super.initState();
    final TaxiLocationController locationController = Get.find<TaxiLocationController>();

    // The wheels only report a time once they are scrolled, so what they open showing has to be
    // held here as well — otherwise confirming without touching them reads as nothing picked.
    final UserData? draft = widget.userData;
    // A draft's start may already be behind the clock, which is why it is being edited.
    final DateTime opening = _openingDateTime(draft?.pickupTime == null
        ? locationController.finalTripDateTime : DateConverter.dateTimeStringToDate(draft!.pickupTime!));

    selectTripDate = draft != null ? opening : locationController.selectedTripDate ?? opening;
    selectTripTime = draft != null ? opening : locationController.selectedTripTime ?? opening;

    if(_startLocked || _instantOnlyDuration) {
      selectTripDate = DateTime.now();
      selectTripTime = selectTripDate;
    }

    final DateTime? ret = draft != null ? RentalCartBuilder.returnAfter(draft, opening) : locationController.returnTripDateTime;
    selectReturnDate = ret ?? selectTripDate;
    selectReturnTime = ret ?? selectTripTime;
  }

  // A start already behind the clock is refused on confirm, so the picker never opens on one.
  DateTime _openingDateTime(DateTime? schedule) {
    if(schedule != null && DateConverter.isAfterCurrentDateTime(schedule)) {
      return schedule;
    }
    return DateTime.now().add(const Duration(minutes: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(Dimensions.radiusLarge), topRight: Radius.circular(Dimensions.radiusLarge)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: Dimensions.paddingSizeLarge),

          // Keeps a long title clear of the corner close button.
          Padding(
            padding: const EdgeInsets.only(right: Dimensions.paddingSizeExtraLarge),
            child: Text(
              widget.isRoundTrip ? 'select_start_and_return_date_and_time'.tr : 'set_date_and_time'.tr,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
            ),
          ),
          const SizedBox(height: 6),
          Text('choose_your_preferable_trip_date_and_time'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor)),
          const SizedBox(height: Dimensions.paddingSizeExtraLarge),

          Flexible(child: SingleChildScrollView(child: Column(children: [

          Container(
            height: 320,
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2), width: 1),
            ),
            child: SfDateRangePicker(
              backgroundColor: Theme.of(context).cardColor,
              // With the start fixed to today, a tap only ever picks the return day.
              selectionMode: widget.isRoundTrip && !_startLocked ? DateRangePickerSelectionMode.range : DateRangePickerSelectionMode.single,
              initialSelectedDate: _startLocked ? selectReturnDate : widget.isRoundTrip ? null : selectTripDate ?? DateTime.now(),
              initialSelectedRange: widget.isRoundTrip && !_startLocked
                  ? PickerDateRange(selectTripDate ?? DateTime.now(), selectReturnDate) : null,
              rangeSelectionColor: Theme.of(context).primaryColor.withValues(alpha: 0.12),
              startRangeSelectionColor: Colors.transparent,
              endRangeSelectionColor: Colors.transparent,
              // Hide the built-in selection layer — the selected look is drawn by _DateCell (with radius + margin).
              selectionColor: Colors.transparent,

              showNavigationArrow: true,
              navigationDirection: DateRangePickerNavigationDirection.horizontal,
              navigationMode: DateRangePickerNavigationMode.snap,
              headerHeight: 56,
              headerStyle: DateRangePickerHeaderStyle(
                backgroundColor: Colors.transparent,
                textAlign: TextAlign.center,
                textStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).textTheme.bodyLarge?.color),
              ),

              monthViewSettings: DateRangePickerMonthViewSettings(
                firstDayOfWeek: 1,
                dayFormat: 'EEEEE',
                viewHeaderHeight: 44,
                viewHeaderStyle: DateRangePickerViewHeaderStyle(
                  backgroundColor: Colors.transparent,
                  textStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor),
                ),
              ),

              // Custom cell rendering so we can add a gap (margin) between dates.
              cellBuilder: (BuildContext context, DateRangePickerCellDetails details) {
                final DateTime midDate = details.visibleDates[details.visibleDates.length ~/ 2];
                if (details.date.month != midDate.month) {
                  return const SizedBox();
                }
                final DateTime now = DateTime.now();
                final bool isToday = details.date.year == now.year && details.date.month == now.month && details.date.day == now.day;
                final bool isDisabled = _instantOnlyDuration
                    ? !isToday : !details.date.isAfter(DateTime(now.year, now.month, now.day - 1));
                final bool isSelected = _isSameDay(details.date, selectTripDate)
                    || (widget.isRoundTrip && _isSameDay(details.date, selectReturnDate));
                final bool inRange = widget.isRoundTrip && !isSelected && _isBetween(details.date);
                return Container(
                  color: inRange ? Theme.of(context).primaryColor.withValues(alpha: 0.12) : Colors.transparent,
                  child: _DateCell(date: details.date, isSelected: isSelected, isDisabled: isDisabled, isToday: isToday),
                );
              },

              onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
                if(_startLocked) {
                  setState(() { selectReturnDate = args.value as DateTime; });
                  return;
                }
                if(widget.isRoundTrip) {
                  final PickerDateRange range = args.value;
                  setState(() {
                    selectTripDate = range.startDate;
                    selectReturnDate = range.endDate ?? range.startDate;
                  });
                  return;
                }
                DateTime selectedDate = DateConverter.dateTimeStringToDate(args.value.toString());
                setState(() { selectTripDate = selectedDate; });
              },
              selectableDayPredicate: (DateTime val) {
                final DateTime now = DateTime.now();
                if(_instantOnlyDuration) {
                  return _isSameDay(val, now);
                }
                return val.isAfter(DateTime(now.year, now.month, now.day - 1));
              },
            ),
          ),

          if(widget.isRoundTrip)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(children: [
                Expanded(child: _startLocked ? _instantStartCard(context) : _timeCard(context, 'start_time'.tr, selectTripTime,
                    (DateTime time) => setState(() => selectTripTime = time),
                    (bool settled) => setState(() => _startWheelSettled = settled))),
                const SizedBox(width: 12),

                Expanded(child: _timeCard(context, 'return_time'.tr, selectReturnTime,
                    (DateTime time) => setState(() => selectReturnTime = time),
                    (bool settled) => setState(() => _returnWheelSettled = settled))),
              ]),
            )
          else Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, 12, 12, 12),
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _TimeSecOfDateTimePickerSheet(
              selectTripTime: selectTripTime,
              callback: (DateTime time) {
                setState(() { selectTripTime = time; });
              },
              scrollOff: (status) {
                setState(() { _startWheelSettled = status; });
              },
            ),
          ),
          ]))),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          if(widget.isRoundTrip)
            SafeArea(child: Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
              child: CustomButton(
                buttonText: 'confirm_date_and_time'.tr,
                radius: Dimensions.radiusDefault,
                onPressed: canUpdate ? _confirmRoundTrip : null,
              ),
            ))
          else SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
              child: GetBuilder<TaxiCartController>(
                builder: (taxiCartController) {
                  return !taxiCartController.isLoading ? Row(children: [
                    TextButton(
                      onPressed: () {
                        Get.find<TaxiLocationController>().setTripTime(DateTime.now());
                        Get.find<TaxiLocationController>().setTripDate(DateTime.now());
                        Get.find<TaxiLocationController>().setFinalTripDateTime(DateTime.now());
                        Get.find<TaxiLocationController>().takeCurrentTime(true);
                        if(widget.userData != null) {
                          _updateUserData(Get.find<TaxiLocationController>().finalTripDateTime!);
                        } else {
                          Get.back();
                        }
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Theme.of(context).disabledColor.withAlpha(80),
                        surfaceTintColor: Theme.of(context).textTheme.bodyLarge?.color,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
                      ),
                      child: Text(
                        'pickup_now'.tr,
                        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyMedium!.color),
                      ),
                    ),
                    const Spacer(),

                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('cancel'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge!.color)),
                    ),
                    const SizedBox(width: 9),

                    CustomButton(
                      buttonText: 'save'.tr,
                      height: 40, width: 80, radius: 5,
                      onPressed: canUpdate ? () {
                        Get.find<TaxiLocationController>().setTripDate(selectTripDate);
                        Get.find<TaxiLocationController>().setTripTime(selectTripTime);
                        DateTime date = DateConverter.formattingTripDateTime(
                          Get.find<TaxiLocationController>().selectedTripTime!,
                          Get.find<TaxiLocationController>().selectedTripDate!,
                        );
                        if(_instantOnlyDuration && !DateConverter.isWithinInstantWindow(date)) {
                          showCustomSnackBar('provider_takes_no_scheduled_trip_start_within_five_minutes'.tr, getXSnackBar: true);
                          return;
                        }
                        // A start inside that window is the trip leaving now, which is never "after"
                        // the clock by the time it is read.
                        if(_instantOnlyDuration || DateConverter.isAfterCurrentDateTime(date)) {
                          Get.find<TaxiLocationController>().takeCurrentTime(DateConverter.isSameDate(date));
                          if(widget.fromCart != null && widget.userData != null) {
                            _updateUserData(date);
                          } else {
                            Get.find<TaxiLocationController>().setFinalTripDateTime(date);
                            Get.back();
                          }
                        } else {
                          showCustomSnackBar('you_cannot_select_before_current_time'.tr, getXSnackBar: true);
                        }
                        date = date;
                      } : null,
                    ),

                  ]) : const Center(child: CircularProgressIndicator(strokeWidth: 3));
                },
              ),
            ),
          ),

        ]),
      ),

      Positioned(
        top: Dimensions.paddingSizeSmall, right: Dimensions.paddingSizeSmall,
        child: GestureDetector(
          onTap: () => Get.back(),
          child: CustomIcon(icon: Icons.close, height: 24, width: 24, color: Colors.grey[500]),
        ),
      ),
    ]);
  }

  bool _isSameDay(DateTime date, DateTime? other) {
    return other != null && date.year == other.year && date.month == other.month && date.day == other.day;
  }

  bool _isBetween(DateTime date) {
    final DateTime? start = selectTripDate;
    final DateTime? end = selectReturnDate;
    return start != null && end != null && date.isAfter(start) && date.isBefore(end);
  }

  Widget _timeCard(BuildContext context, String label, DateTime? time, Function(DateTime) onChanged, Function(bool) onScrollSettled) {
    return _roundTripCard(context, label, _TimeWheelPicker(time: time, onTimeChange: onChanged, scrollOff: onScrollSettled));
  }

  Widget _roundTripCard(BuildContext context, String label, Widget child) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge)),
        const SizedBox(height: 12),
        child,
      ]),
    );
  }

  void _confirmRoundTrip() {
    if(selectTripDate == null || selectTripTime == null || selectReturnDate == null || selectReturnTime == null) {
      showCustomSnackBar('select_date_and_time'.tr, getXSnackBar: true);
      return;
    }
    if(_startLocked) {
      _confirmInstantRoundTrip();
      return;
    }

    DateTime start = DateConverter.formattingTripDateTime(selectTripTime!, selectTripDate!);
    final DateTime returnAt = DateConverter.formattingTripDateTime(selectReturnTime!, selectReturnDate!);
    if(DateConverter.isWithinInstantWindow(start)) {
      start = DateTime.now();
    } else if(!DateConverter.isAfterCurrentDateTime(start)) {
      showCustomSnackBar('you_cannot_select_before_current_time'.tr, getXSnackBar: true);
      return;
    }
    if(!returnAt.isAfter(start)) {
      showCustomSnackBar('return_time_must_be_after_start_time'.tr, getXSnackBar: true);
      return;
    }
    if(widget.userData != null) {
      _updateUserData(start, returnAt: returnAt);
      return;
    }

    final TaxiLocationController locationController = Get.find<TaxiLocationController>();
    locationController.setTripDate(start, willUpdate: false);
    locationController.setTripTime(start, willUpdate: false);
    locationController.takeCurrentTime(DateConverter.isSameDate(start), willUpdate: false);
    locationController.setFinalTripDateTime(start);
    locationController.setReturnTripDateTime(returnAt);
    Get.back();
  }

  void _confirmInstantRoundTrip() {
    final DateTime returnAt = DateConverter.formattingTripDateTime(selectReturnTime!, selectReturnDate!);
    if(!DateConverter.isAfterCurrentDateTime(returnAt)) {
      showCustomSnackBar('return_time_must_be_after_start_time'.tr, getXSnackBar: true);
      return;
    }
    if(widget.userData != null) {
      _updateUserData(DateTime.now(), returnAt: returnAt);
      return;
    }

    final TaxiLocationController locationController = Get.find<TaxiLocationController>();
    locationController.setReturnTripDateTime(returnAt);
    locationController.setTripStartNow();
    Get.back();
  }

  Widget _instantStartCard(BuildContext context) {
    return _roundTripCard(context, 'start_time'.tr, SizedBox(
      height: _TimeWheelPicker.height,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('now'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
        const SizedBox(height: 2),
        Text(
          DateConverter.dateToTimeOnly(DateTime.now()),
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
        ),
      ]),
    ));
  }

  void _updateUserData(DateTime date, {DateTime? returnAt}) {
    final CarCart cart = RentalCartBuilder.rescheduleFromDraft(userData: widget.userData!, pickupTime: date, returnAt: returnAt);
    Get.find<TaxiCartController>().updateUserData(cart: cart, userId: widget.userData!.id!).then((success) {
      if(success) {
        Get.back();
        Get.find<TaxiCartController>().getCarCartList();
      }
    });
  }
}

class _DateCell extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final bool isDisabled;
  final bool isToday;
  const _DateCell({required this.date, required this.isSelected, required this.isDisabled, required this.isToday});

  @override
  Widget build(BuildContext context) {
    Color background = Colors.transparent;
    Color textColor = Theme.of(context).textTheme.bodyLarge!.color!;
    Border? border;
    if (isSelected) {
      background = Theme.of(context).primaryColor;
      textColor = Colors.white;
    } else if (isDisabled) {
      background = Theme.of(context).disabledColor.withValues(alpha: 0.08);
      textColor = Theme.of(context).disabledColor;
    } else if (isToday) {
      // Same shape as selected, but transparent fill with a primary-colored border.
      border = Border.all(color: Theme.of(context).primaryColor, width: 1);
      textColor = Theme.of(context).primaryColor;
    }

    return Container(
      margin: const EdgeInsets.all(2.5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        border: border,
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ),
      child: Text(
        date.day.toString(),
        style: isSelected
            ? robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: textColor)
            : robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: textColor),
      ),
    );
  }
}

// SUMMARY
// Rental date and time bottom sheet: a calendar for the trip day (or the start-to-return range on a round trip)
// with start and return time wheels, validating the picked moment and saving it to the trip or a cart draft.
