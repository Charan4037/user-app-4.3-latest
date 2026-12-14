part of 'rental_date_time_picker_sheet.dart';

class _TimeSecOfDateTimePickerSheet extends StatefulWidget {
  final DateTime? selectTripTime;
  final Function(DateTime) callback;
  final Function(bool) scrollOff;
  const _TimeSecOfDateTimePickerSheet({this.selectTripTime, required this.callback, required this.scrollOff});

  @override
  State<_TimeSecOfDateTimePickerSheet> createState() => _TimeSecOfDateTimePickerSheetState();
}

class _TimeSecOfDateTimePickerSheetState extends State<_TimeSecOfDateTimePickerSheet> {

  @override
  void initState() {
    super.initState();
    Get.find<TaxiLocationController>().setTripDate(widget.selectTripTime ?? DateTime.now(), willUpdate: false);
    Get.find<TaxiLocationController>().setTripTime(widget.selectTripTime ?? DateTime.now(), willUpdate: false);
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      // Capped so a long translation wraps instead of squeezing the wheels.
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 110),
        child: Text('start_time'.tr, maxLines: 2, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge)),
      ),
      const SizedBox(width: 32),

      Expanded(child: _TimeWheelPicker(time: widget.selectTripTime, onTimeChange: widget.callback, scrollOff: widget.scrollOff)),
    ]);
  }
}

class _TimeWheelPicker extends StatefulWidget {
  final DateTime? time;
  final Function(DateTime) onTimeChange;
  final Function(bool) scrollOff;
  const _TimeWheelPicker({this.time, required this.onTimeChange, required this.scrollOff});

  // Matches the AM/PM pair: two 40px buttons inside a 1px border.
  static const double height = 82;

  @override
  State<_TimeWheelPicker> createState() => _TimeWheelPickerState();
}

class _TimeWheelPickerState extends State<_TimeWheelPicker> {
  final GlobalKey<TimePickerSpinnerState> _spinnerKey = GlobalKey<TimePickerSpinnerState>();

  @override
  Widget build(BuildContext context) {
    final bool isPm = (widget.time ?? DateTime.now()).hour >= 12;
    return Row(children: [
      // The two wheels share whatever width the AM/PM pair leaves, less the colon between them.
      Expanded(child: LayoutBuilder(builder: (context, constraints) => TimePickerSpinner(
        key: _spinnerKey,
        time: widget.time,
        is24HourMode: false,
        showAmPmInline: false,
        normalTextStyle: robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.8), fontSize: Dimensions.fontSizeDefault),
        highlightedTextStyle: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).textTheme.bodyLarge!.color),
        spacing: Dimensions.paddingSizeDefault,
        itemHeight: 28,
        itemWidth: (constraints.maxWidth - 20) / 2,
        alignment: Alignment.center,
        isForce2Digits: true,
        onTimeChange: widget.onTimeChange,
        scrollOff: widget.scrollOff,
        wheelDecoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(Dimensions.radiusMedium)),
      ))),
      const SizedBox(width: 16),

      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
          border: Border.all(color: Theme.of(context).cardColor),
          borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _amPmButton(context, 'am'.tr, !isPm, 1),
          _amPmButton(context, 'pm'.tr, isPm, 2),
        ]),
      ),
    ]);
  }

  Widget _amPmButton(BuildContext context, String label, bool isSelected, int value) {
    return InkWell(
      onTap: () => _spinnerKey.currentState?.setAmPm(value),
      child: Container(
        width: 40, height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
        ),
        child: Text(label, style: robotoBold.copyWith(
          fontSize: Dimensions.fontSizeDefault,
          color: isSelected ? Colors.white : Theme.of(context).disabledColor,
        )),
      ),
    );
  }
}

class ItemScrollPhysics extends ScrollPhysics {
  final double? itemHeight;
  final double targetPixelsLimit;

  const ItemScrollPhysics({
    super.parent,
    this.itemHeight,
    this.targetPixelsLimit = 3.0,
  }) : assert(itemHeight != null && itemHeight > 0);

  @override
  ItemScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return ItemScrollPhysics(parent: buildParent(ancestor), itemHeight: itemHeight);
  }

  double _getItem(ScrollPosition position) {
    double maxScrollItem = (position.maxScrollExtent / itemHeight!).floorToDouble();
    return min(max(0, position.pixels / itemHeight!), maxScrollItem);
  }

  double _getPixels(ScrollPosition position, double item) {
    return item * itemHeight!;
  }

  double _getTargetPixels(ScrollPosition position, Tolerance tolerance, double velocity) {
    double item = _getItem(position);
    if (velocity < -tolerance.velocity) {
      item -= targetPixelsLimit;
    } else if (velocity > tolerance.velocity) {
      item += targetPixelsLimit;
    }
    return _getPixels(position, item.roundToDouble());
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    Tolerance tolerance = const Tolerance();
    final double target = _getTargetPixels(position as ScrollPosition, tolerance, velocity);
    if (target != position.pixels) {
      return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: tolerance);
    }
    return null;
  }

  @override
  bool get allowImplicitScrolling => false;
}

typedef SelectedIndexCallback = void Function(int);
typedef TimePickerCallback = void Function(DateTime);

// SUMMARY
// Time pickers of the rental date and time sheet: the boxed hour and minute wheels with an AM/PM toggle,
// and the single-trip start time row built on them, reporting the picked time and wheel settle state.
