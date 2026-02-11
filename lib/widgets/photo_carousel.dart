import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:hotel_ci/config/colors.dart';

class PhotoCarousel extends StatefulWidget {
  final List<String> urls;
  final double height;

  const PhotoCarousel({
    super.key,
    required this.urls,
    this.height = 250,
  });

  @override
  State<PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<PhotoCarousel> {
  final _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.urls.isEmpty) {
      return Container(
        height: widget.height,
        color: AppColors.outline,
        child: const Center(
          child: Icon(Icons.photo_library_outlined,
              size: 48, color: AppColors.textSecondary),
        ),
      );
    }

    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.urls.length,
            itemBuilder: (context, index) {
              return CachedNetworkImage(
                imageUrl: widget.urls[index],
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, __) => Container(
                  color: AppColors.outline,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.outline,
                  child: const Icon(Icons.broken_image, size: 48),
                ),
              );
            },
          ),
          if (widget.urls.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Center(
                child: SmoothPageIndicator(
                  controller: _controller,
                  count: widget.urls.length,
                  effect: const WormEffect(
                    dotHeight: 6,
                    dotWidth: 6,
                    activeDotColor: Colors.white,
                    dotColor: Colors.white54,
                    spacing: 6,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
