import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:badges/badges.dart' as badges;
import 'package:my_app/core/utils/responsive_utils.dart';
import 'package:my_app/core/utils/style_utils.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_text.dart';
import 'package:my_app/presentation/widgets/common/search_bar.dart' as custom;
import 'package:my_app/presentation/widgets/common/notification_button.dart';

/// 首页头部组件
class HomeHeader extends StatelessWidget {
  final bool isMobile;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationTap;

  const HomeHeader({
    super.key,
    required this.isMobile,
    this.onSearchTap,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return _MobileHeader(
        onSearchTap: onSearchTap,
        onNotificationTap: onNotificationTap,
      );
    }

    return _TabletHeader(
      onSearchTap: onSearchTap,
      onNotificationTap: onNotificationTap,
    );
  }
}

/// 手机版头部
class _MobileHeader extends StatelessWidget {
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationTap;

  const _MobileHeader({
    this.onSearchTap,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResponsiveTitleText('欢迎回来！')
            .animate()
            .fadeIn(duration: 400.ms)
            .slideY(begin: -0.2, end: 0),
        SizedBox(
          height: ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 8.0,
            tabletSize: 8.0,
          ),
        ),
        ResponsiveSubtitleText('今天是美好的一天')
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: -0.2, end: 0),
      ],
    );
  }
}

/// 平板版头部
class _TabletHeader extends StatelessWidget {
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationTap;

  const _TabletHeader({
    this.onSearchTap,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveTitleText('欢迎回来！')
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: -0.2, end: 0),
            SizedBox(
              height: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 8.0,
                tabletSize: 8.0,
              ),
            ),
            ResponsiveSubtitleText('今天是美好的一天')
                .animate()
                .fadeIn(duration: 500.ms)
                .slideY(begin: -0.2, end: 0),
          ],
        ),
        Row(
          children: [
            custom.CustomSearchBar(
              width: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 200.0,
                tabletSize: 300.0,
              ),
              onTap: onSearchTap,
            ),
            SizedBox(
              width: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 16.0,
                tabletSize: 16.0,
              ),
            ),
            NotificationButton(
              badgeCount: 3,
              onTap: onNotificationTap,
            ),
          ],
        ),
      ],
    );
  }
}
