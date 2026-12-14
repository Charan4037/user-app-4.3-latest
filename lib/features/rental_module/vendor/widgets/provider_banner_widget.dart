import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/rental_module/vendor/domain/models/vendor_banner_model.dart';
import 'package:url_launcher/url_launcher_string.dart';

class ProviderBannerWidget extends StatelessWidget {
  final List<VendorBannerModel> banners;
  final double height;
  const ProviderBannerWidget({super.key, required this.banners, required this.height});

  @override
  Widget build(BuildContext context) {
    return CarouselSlider.builder(
      itemCount: banners.length,
      itemBuilder: (context, index, realIndex) => InkWell(
        onTap: () => _openLink(banners[index]),
        child: SizedBox.expand(child: CustomImage(image: banners[index].imageFullUrl ?? '', fit: BoxFit.fill)),
      ),
      options: CarouselOptions(
        height: height,
        viewportFraction: 1,
        enableInfiniteScroll: banners.length > 1,
        autoPlay: banners.length > 1,
        autoPlayInterval: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> _openLink(VendorBannerModel banner) async {
    if (banner.type != 'default') return;
    final String url = banner.link ?? '';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url, mode: LaunchMode.externalApplication);
    } else {
      showCustomSnackBar('unable_to_found_url'.tr);
    }
  }
}

// SUMMARY
// Auto-playing banner carousel that fills the rental provider header. Opens the banner's link in the
// browser when tapped.
