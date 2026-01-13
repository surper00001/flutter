import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:my_app/core/utils/responsive_utils.dart';
import 'package:my_app/core/utils/style_utils.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_card.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_text.dart';
import 'package:my_app/data/models/home_models.dart';

/// 统计卡片组件
class StatCard extends StatelessWidget {
  final StatItem item;
  final int index;

  const StatCard({
    super.key,
    required this.item,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSize(
                    context: context,
                    mobileSize: 10.0,
                    tabletSize: 12.0,
                  ),
                ),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(
                    StyleUtils.borderRadius(context, mobile: 12.0),
                  ),
                ),
                child: Icon(
                  item.icon,
                  color: item.color,
                  size: ResponsiveUtils.responsiveSize(
                    context: context,
                    mobileSize: 20.0,
                    tabletSize: 24.0,
                  ),
                ),
              ),
              Icon(
                Icons.more_vert,
                color: Colors.grey,
                size: ResponsiveUtils.responsiveSize(
                  context: context,
                  mobileSize: 20.0,
                  tabletSize: 20.0,
                ),
              ),
            ],
          ),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 16.0,
              tabletSize: 16.0,
            ),
          ),
          ResponsiveText(
            item.title,
            mobileFontSize: 12.0,
            tabletFontSize: 14.0,
            color: Colors.grey[600],
          ),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 8.0,
              tabletSize: 8.0,
            ),
          ),
          ResponsiveText(
            item.value,
            mobileFontSize: 24.0,
            tabletFontSize: 28.0,
            fontWeight: FontWeight.bold,
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: (index * 100).ms)
        .slideY(begin: 0.2, end: 0);
  }
}
