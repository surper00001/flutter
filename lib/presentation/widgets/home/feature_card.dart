import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:my_app/core/utils/responsive_utils.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_card.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_text.dart';
import 'package:my_app/data/models/home_models.dart';

/// 功能卡片组件
class FeatureCard extends StatelessWidget {
  final FeatureItem item;
  final int index;
  final VoidCallback? onTap;

  const FeatureCard({
    super.key,
    required this.item,
    required this.index,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 12.0,
                tabletSize: 16.0,
              ),
            ),
            decoration: BoxDecoration(
              color: item.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.icon,
              size: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 24.0,
                tabletSize: 32.0,
              ),
              color: item.color,
            ),
          ),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 12.0,
              tabletSize: 12.0,
            ),
          ),
          ResponsiveText(
            item.title,
            mobileFontSize: 14.0,
            tabletFontSize: 16.0,
            fontWeight: FontWeight.bold,
          ),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 4.0,
              tabletSize: 4.0,
            ),
          ),
          ResponsiveText(
            '${item.count} 项',
            mobileFontSize: 12.0,
            tabletFontSize: 12.0,
            color: Colors.grey[600],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms, delay: (index * 50).ms)
        .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1));
  }
}
