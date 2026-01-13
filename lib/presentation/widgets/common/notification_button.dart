import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:badges/badges.dart' as badges;
import 'package:my_app/core/utils/responsive_utils.dart';
import 'package:my_app/core/utils/style_utils.dart';

/// 通知按钮组件
class NotificationButton extends StatelessWidget {
  final int badgeCount;
  final VoidCallback? onTap;

  const NotificationButton({
    super.key,
    this.badgeCount = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: badges.Badge(
        badgeContent: Text(
          badgeCount > 99 ? '99+' : '$badgeCount',
          style: TextStyle(
            color: Colors.white,
            fontSize: ResponsiveUtils.responsiveFontSize(
              context: context,
              mobileSize: 10.0,
              tabletSize: 12.0,
            ),
          ),
        ),
        showBadge: badgeCount > 0,
        child: Container(
          width: ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 40.0,
            tabletSize: 48.0,
          ),
          height: ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 40.0,
            tabletSize: 48.0,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: Icon(
            Icons.notifications_outlined,
            color: Colors.grey,
            size: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 20.0,
              tabletSize: 24.0,
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms)
        .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1));
  }
}
