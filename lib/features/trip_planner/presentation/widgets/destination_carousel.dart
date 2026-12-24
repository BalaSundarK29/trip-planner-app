import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../domain/entities/city.dart';

class DestinationCarousel extends StatefulWidget {
  const DestinationCarousel({
    required this.cities,
    required this.selectedCity,
    required this.onCitySelected,
    super.key,
  });

  final List<City> cities;
  final String? selectedCity;
  final ValueChanged<String> onCitySelected;

  @override
  State<DestinationCarousel> createState() => _DestinationCarouselState();
}

class _DestinationCarouselState extends State<DestinationCarousel> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.78);
  }

  @override
  void didUpdateWidget(covariant DestinationCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedCity != widget.selectedCity) {
      _moveToSelectedCity();
    }
  }

  void _moveToSelectedCity() {
    final selectedIndex = widget.cities.indexWhere(
      (city) => city.name == widget.selectedCity,
    );

    if (selectedIndex < 0 || !_pageController.hasClients) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;

      _pageController.animateToPage(
        selectedIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  String _imageUri(String path) {
    final uri = Uri.parse(path);

    if (uri.hasScheme) {
      return path;
    }

    return Uri.parse(AppConfig.apiBaseUrl).resolve(path).toString();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cities.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = math.min(constraints.maxWidth * 0.78, 320.0);

        // Height is calculated from card width instead of hardcoded.
        final cardHeight = cardWidth / 1.65;

        return SizedBox(
          height: cardHeight + 8,
          child: PageView.builder(
            controller: _pageController,
            padEnds: false,
            itemCount: widget.cities.length,
            itemBuilder: (context, index) {
              final city = widget.cities[index];
              final selected = city.name == widget.selectedCity;

              return Padding(
                padding: const EdgeInsets.only(
                  left: 6,
                  right: 6,
                  top: 4,
                  bottom: 4,
                ),
                child: _DestinationCard(
                  city: city,
                  selected: selected,
                  imageUrl: _imageUri(city.imageUrl),
                  onTap: () => widget.onCitySelected(city.name),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.city,
    required this.selected,
    required this.imageUrl,
    required this.onTap,
  });

  final City city;
  final bool selected;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Material(
      elevation: selected ? 5 : 2,
      color: const Color(0xFFE7EEF6),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? primaryColor : Colors.transparent,
              width: 2,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              SvgPicture.network(
                imageUrl,
                fit: BoxFit.cover,
                placeholderBuilder: (_) =>
                    const Center(child: CircularProgressIndicator()),
                errorBuilder: (_, _, _) {
                  return const Center(
                    child: Icon(Icons.landscape_outlined, size: 48),
                  );
                },
              ),

              const Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: 0.38,
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xCC102A43)],
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                left: 16,
                bottom: 14,
                right: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        city.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (selected)
                      const Icon(Icons.check_circle, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
