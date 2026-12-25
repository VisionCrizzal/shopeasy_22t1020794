import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class _PromoSlide {
  final String badge;
  final String title;
  final String subtitle;
  final String imagePath;
  final String category;

  const _PromoSlide({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.category,
  });
}

const List<_PromoSlide> _promoSlides = [
  _PromoSlide(
    badge: 'FLASH SALE -24%',
    title: 'Laptop & UltraBook đồ họa',
    subtitle: 'Hiệu năng mạnh mẽ, freeship đơn từ 500k',
    imagePath: 'assets/wallpaper/wallpaper_1.jpg',
    category: 'Laptop',
  ),
  _PromoSlide(
    badge: 'ƯU ĐÃI NỔI BẬT',
    title: 'Smartphone thế hệ mới',
    subtitle: 'Màn hình OLED 120Hz, bảo hành chính hãng',
    imagePath: 'assets/wallpaper/wallpaper_2.jpg',
    category: 'Điện thoại',
  ),
  _PromoSlide(
    badge: 'HÀNG MỚI VỀ',
    title: 'Âm thanh & Phụ kiện chất',
    subtitle: 'Tai nghe chống ồn, chuẩn Hi-Res Audio',
    imagePath: 'assets/wallpaper/wallpaper_3.jpg',
    category: 'Âm thanh',
  ),
];

/// Banner khuyến mãi tự trượt trên Trang chủ ShopEasy (tái dụng carousel_slider từ Bài tập 2).
class HomePromoCarousel extends StatefulWidget {
  final ValueChanged<String> onSelectCategory;

  const HomePromoCarousel({
    super.key,
    required this.onSelectCategory,
  });

  @override
  State<HomePromoCarousel> createState() => _HomePromoCarouselState();
}

class _HomePromoCarouselState extends State<HomePromoCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= 700;
        final double height = isWide ? 200 : 164;
        final double viewportFraction = isWide ? 0.65 : 0.92;

        return Column(
          children: [
            CarouselSlider.builder(
              itemCount: _promoSlides.length,
              options: CarouselOptions(
                height: height,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 4),
                enlargeCenterPage: true,
                viewportFraction: viewportFraction,
                onPageChanged: (int index, _) {
                  setState(() => _currentIndex = index);
                },
              ),
              itemBuilder: (BuildContext context, int index, int _) {
                final _PromoSlide slide = _promoSlides[index];
                return _PromoSlideCard(
                  slide: slide,
                  onTap: () => widget.onSelectCategory(slide.category),
                );
              },
            ),
            const SizedBox(height: AppSizes.paddingS),
            _CarouselIndicatorDots(
              count: _promoSlides.length,
              currentIndex: _currentIndex,
            ),
          ],
        );
      },
    );
  }
}

class _PromoSlideCard extends StatelessWidget {
  final _PromoSlide slide;
  final VoidCallback onTap;

  const _PromoSlideCard({required this.slide, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusL),
      child: Material(
        color: AppColors.primary,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                slide.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext context, Object error, StackTrace? _) {
                  return const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  );
                },
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.72),
                      Colors.black.withValues(alpha: 0.25),
                    ],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingS,
                        vertical: AppSizes.paddingXS,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                      child: Text(
                        slide.badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingXS),
                    Text(
                      slide.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      slide.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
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

class _CarouselIndicatorDots extends StatelessWidget {
  final int count;
  final int currentIndex;

  const _CarouselIndicatorDots({
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (int index) {
        final bool isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 20 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.divider,
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
          ),
        );
      }),
    );
  }
}
