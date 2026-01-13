import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui' show Offset;
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:my_app/core/utils/responsive_utils.dart';
import 'package:my_app/core/utils/style_utils.dart';
import 'package:my_app/data/models/home_models.dart';

/// Banner 轮播图组件
class BannerCarousel extends StatelessWidget {
  final List<BannerItem> items;
  final PageController controller;
  final VoidCallback? onItemTap;

  const BannerCarousel({
    super.key,
    required this.items,
    required this.controller,
    this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ResponsiveUtils.responsiveSize(
        context: context,
        mobileSize: 160.0,
        tabletSize: 200.0,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(
          StyleUtils.borderRadius(context, mobile: 20.0, tablet: 20.0),
        ),
        boxShadow: StyleUtils.cardShadow(context),
      ),
      child: Stack(
        children: [
          PageView.builder(
            controller: controller,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _BannerItemWidget(
                item: item,
                onTap: onItemTap,
              );
            },
          ),
          // 指示器
          Positioned(
            bottom: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 16.0,
              tabletSize: 16.0,
            ),
            left: 0,
            right: 0,
            child: Center(
              child: SmoothPageIndicator(
                controller: controller,
                count: items.length,
                effect: ExpandingDotsEffect(
                  dotColor: Colors.white.withOpacity(0.3),
                  activeDotColor: Colors.white,
                  dotHeight: 8.h,
                  dotWidth: 8.w,
                  expansionFactor: 3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner 项组件
class _BannerItemWidget extends StatelessWidget {
  final BannerItem item;
  final VoidCallback? onTap;

  const _BannerItemWidget({
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 8.0,
            tabletSize: 8.0,
          ),
        ),
        decoration: BoxDecoration(
          gradient: StyleUtils.gradientBackground(item.color),
          borderRadius: BorderRadius.circular(
            StyleUtils.borderRadius(context, mobile: 20.0, tablet: 20.0),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSize(
                    context: context,
                    mobileSize: 20.0,
                    tabletSize: 32.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item.icon,
                      size: ResponsiveUtils.responsiveSize(
                        context: context,
                        mobileSize: 36.0,
                        tabletSize: 48.0,
                      ),
                      color: Colors.white,
                    ),
                    SizedBox(
                      height: ResponsiveUtils.responsiveSize(
                        context: context,
                        mobileSize: 12.0,
                        tabletSize: 12.0,
                      ),
                    ),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: ResponsiveUtils.responsiveFontSize(
                          context: context,
                          mobileSize: 20.0,
                          tabletSize: 28.0,
                        ),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(
                      height: ResponsiveUtils.responsiveSize(
                        context: context,
                        mobileSize: 8.0,
                        tabletSize: 8.0,
                      ),
                    ),
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        fontSize: ResponsiveUtils.responsiveFontSize(
                          context: context,
                          mobileSize: 14.0,
                          tabletSize: 16.0,
                        ),
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 500.ms)
          .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
    );
  }
}
