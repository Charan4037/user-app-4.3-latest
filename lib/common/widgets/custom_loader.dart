import 'package:flutter/material.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';

class CustomLoaderWidget extends StatelessWidget {
  const CustomLoaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Center(child: Container(
      height: 88, width: 88,
      decoration: BoxDecoration(
        color: t.dialogSurface, borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        border: Border.all(color: t.dialogBorder),
      ),
      alignment: Alignment.center,
      child: const SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 3)),
    ));
  }
}

// SUMMARY
// Small rounded card with a spinner, shown over the page while an action is in progress.
