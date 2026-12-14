part of '../rental_vehicle_details_screen.dart';

class _HeaderSection extends StatefulWidget {
  const _HeaderSection({required this.vehicle});

  final VehicleModel vehicle;

  @override
  State<_HeaderSection> createState() => _HeaderSectionState();
}

class _HeaderSectionState extends State<_HeaderSection> {
  static const double _heroHeight = 325;
  // The strip's tiles are square, so the one size settles both the tile and the room the strip keeps for it.
  static const double _thumbnailSize = 54;

  int _selectedImage = 0;

  @override
  Widget build(BuildContext context) {
    final List<String> images = _images();
    final String hero = images.isEmpty ? '' : images[_selectedImage.clamp(0, images.length - 1)];

    return Column(children: [
      SizedBox(
        height: _heroHeight,
        width: double.infinity,
        child: Stack(children: [
          Positioned.fill(child: CustomImage(
            image: hero, fit: BoxFit.cover,
            cacheWidth: ImageCacheHelper.widthPixels(context, null),
          )),

          Positioned(
            right: Dimensions.paddingSizeLarge,
            bottom: Dimensions.paddingSizeLarge,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
              decoration: BoxDecoration(
                color: const Color(0xFF1FBC73),
                borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
              ),
              child: Text(
                ((widget.vehicle.status ?? 0) == 1 ? 'available_now' : 'unavailable').tr,
                style: robotoMedium.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeSmall),
              ),
            ),
          ),
        ]),
      ),

      // A single picture is already the hero; a strip of one to choose from says nothing.
      if(images.length > 1)
        Container(
          // Blended, not translucent: the page behind carries this same tint, and a see-through
          // one would lay it twice and come out darker than the surface it belongs to.
          color: Color.alphaBlend(
            Theme.of(context).disabledColor.withValues(alpha: 0.08), Theme.of(context).cardColor,
          ),
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
          height: _thumbnailSize + (Dimensions.paddingSizeSmall * 2),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            itemCount: images.length,
            separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeSmall),
            itemBuilder: (_, int index) => _thumbnail(context, images[index], index),
          ),
        ),
    ]);
  }

  Widget _thumbnail(BuildContext context, String image, int index) {
    final bool isSelected = index == _selectedImage;

    return InkWell(
      onTap: isSelected ? null : () => setState(() => _selectedImage = index),
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: Container(
        width: _thumbnailSize, height: _thumbnailSize,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(
            color: isSelected ? Theme.of(context).textTheme.bodyLarge!.color! : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          child: CustomImage(
            image: image, fit: BoxFit.cover, height: double.infinity, width: double.infinity,
            cacheWidth: ImageCacheHelper.widthPixels(context, _thumbnailSize),
          ),
        ),
      ),
    );
  }

  // The thumbnail leads the strip: the API keeps it apart from the gallery, and it is the picture
  // the vehicle was shown with everywhere else.
  List<String> _images() {
    final List<String> images = (widget.vehicle.imagesFullUrl ?? const <String?>[])
        .whereType<String>().where((String image) => image.isNotEmpty).toList();

    final String? thumbnail = widget.vehicle.thumbnailFullUrl;
    if(thumbnail != null && thumbnail.isNotEmpty && !images.contains(thumbnail)) {
      images.insert(0, thumbnail);
    }
    return images;
  }
}


class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color background;
  final VoidCallback onTap;
  const _CircleIconButton({required this.icon, required this.background, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, color: Theme.of(context).textTheme.bodyLarge!.color, size: 20),
      ),
    );
  }
}

class _PinnedHeaderActions extends StatefulWidget {
  const _PinnedHeaderActions({required this.vehicle, required this.isExistInCartPosition, required this.progress});

  final VehicleModel vehicle;
  final int isExistInCartPosition;
  final double progress;

  @override
  State<_PinnedHeaderActions> createState() => _PinnedHeaderActionsState();
}

class _PinnedHeaderActionsState extends State<_PinnedHeaderActions> {
  int cartQuantity = 1;

  @override
  Widget build(BuildContext context) {
    final double progress = widget.progress;

    // Over the photograph the circles are solid so the icons read against it; over the bar they
    // settle into the bar's own tint, and the row slides into the slots the bar leaves for them.
    final Color background = Color.lerp(
      Theme.of(context).cardColor,
      Theme.of(context).disabledColor.withValues(alpha: 0.08),
      progress,
    )!;
    final double top = MediaQuery.paddingOf(context).top
        + _lerp(_HeaderGrid.heroTop, _HeaderGrid.barTop, progress);

    return Padding(
      padding: EdgeInsets.fromLTRB(_HeaderGrid.side, top, _HeaderGrid.side, 0),
      child: Row(children: [
        _CircleIconButton(icon: Icons.arrow_back, background: background, onTap: () => Get.back()),
        const Spacer(),

        Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: TaxiAddFavouriteView(favIconSize: 20, vehicle: widget.vehicle),
        ),
      ]),
    );
  }

  double _lerp(double from, double to, double progress) => from + ((to - from) * progress);
}

// The bar and the pinned controls are laid out from the same numbers, so the circles land exactly
// in the room the bar keeps for them and share a left edge with the title and the tabs.
class _HeaderGrid {
  static const double control = 40;
  static const double side = Dimensions.paddingSizeLarge;
  static const double barTop = Dimensions.paddingSizeSmall;
  static const double heroTop = Dimensions.paddingSizeDefault;

  // The tab labels carry their own padding, which has to come off so their text starts on the edge.
  static const double tabListSide = side - Dimensions.paddingSizeSmall;
}

class _AppBarTab {
  final String label;
  final VoidCallback onTap;
  const _AppBarTab({required this.label, required this.onTap});
}

class _DetailsAppBar extends StatefulWidget {
  const _DetailsAppBar({required this.vehicle, required this.tabs, required this.selectedIndex});
  final VehicleModel vehicle;
  final List<_AppBarTab> tabs;
  final int selectedIndex;

  @override
  State<_DetailsAppBar> createState() => _DetailsAppBarState();
}

class _DetailsAppBarState extends State<_DetailsAppBar> {
  late List<GlobalKey> _tabKeys = List<GlobalKey>.generate(widget.tabs.length, (_) => GlobalKey());

  @override
  void didUpdateWidget(_DetailsAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if(oldWidget.tabs.length != widget.tabs.length) {
      _tabKeys = List<GlobalKey>.generate(widget.tabs.length, (_) => GlobalKey());
    }
    if(oldWidget.selectedIndex != widget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ensureSelectedTabVisible());
    }
  }

  void _ensureSelectedTabVisible() {
    if(widget.selectedIndex < 0 || widget.selectedIndex >= _tabKeys.length) return;
    final BuildContext? ctx = _tabKeys[widget.selectedIndex].currentContext;
    if(ctx == null) return;
    Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 250), curve: Curves.easeInOut, alignment: 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.only(top: topPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Theme.of(context).disabledColor.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(_HeaderGrid.side, _HeaderGrid.barTop, _HeaderGrid.side, _HeaderGrid.barTop),
          // The back, cart and favourite controls are pinned above this bar and never scroll, so
          // the row only holds the space they land in.
          child: Row(children: [
            const SizedBox(width: _HeaderGrid.control, height: _HeaderGrid.control),
            const SizedBox(width: Dimensions.paddingSizeDefault),

            Expanded(child: Text(
              widget.vehicle.name ?? '',
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            )),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            GetBuilder<TaxiCartController>(builder: (taxiCartController) {
              if(taxiCartController.cartList.isEmpty) return const SizedBox.shrink();
              return const SizedBox(width: _HeaderGrid.control + Dimensions.paddingSizeDefault);
            }),

            const SizedBox(width: _HeaderGrid.control),
          ]),
        ),

        if(widget.tabs.isNotEmpty)
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: _HeaderGrid.tabListSide),
              itemCount: widget.tabs.length,
              separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeSmall),
              itemBuilder: (_, i) {
                final _AppBarTab tab = widget.tabs[i];
                final bool isSelected = i == widget.selectedIndex;
                final Color primary = Theme.of(context).primaryColor;
                return InkWell(
                  key: _tabKeys[i],
                  onTap: tab.onTap,
                  child: IntrinsicWidth(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                        child: Text(
                          tab.label,
                          textAlign: TextAlign.center,
                          style: robotoBold.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: isSelected ? primary : Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                      const Spacer(),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 2,
                        margin: const EdgeInsets.fromLTRB(Dimensions.paddingSizeExtraSmall, 0, Dimensions.paddingSizeExtraSmall, 2),
                        decoration: BoxDecoration(
                          color: isSelected ? primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
      ]),
    );
  }
}
