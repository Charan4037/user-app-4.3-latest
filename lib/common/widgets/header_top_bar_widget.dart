import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class HeaderTopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBackPressed;
  const HeaderTopBar({super.key, required this.title, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Row(
        children: [
          const SizedBox(width: Dimensions.paddingSizeDefault),
          GestureDetector(
            onTap: onBackPressed ?? Get.back,
            child: Container(
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeDefault),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// SUMMARY
// Title row for green page headers: a translucent back button and the page title in white, shown
// under the status bar.
