import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/dialog_frame_widget.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class DemoResetDialogWidget extends StatefulWidget {
  const DemoResetDialogWidget({super.key});

  @override
  State<DemoResetDialogWidget> createState() => _DemoResetDialogWidgetState();
}

class _DemoResetDialogWidgetState extends State<DemoResetDialogWidget> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return DialogFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const DialogBadge(icon: Icons.timer_outlined),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Text('session_time_out'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: t.text)),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        Text('though_it_is_demo_text'.tr, textAlign: TextAlign.center, style: robotoRegular.copyWith(color: t.textSecondary)),
        const SizedBox(height: Dimensions.paddingSizeExtraLarge),

        _isLoading ? const SizedBox(height: 48, child: Center(child: CircularProgressIndicator())) : DialogButtons(
          primaryText: 'okay'.tr,
          onPrimary: () async {
            setState(() => _isLoading = true);
            await Get.find<SplashController>().getConfigData(fromDemoReset: true);
            setState(() => _isLoading = false);
          },
        ),
      ]),
    );
  }
}

// SUMMARY
// Dialog shown when the demo session times out. Explains the reset and reloads the app configuration when the user taps okay.
