import 'package:flutter/material.dart';
import 'package:my_app/core/utils/responsive_utils.dart';

/// 响应式卡片组件
class ResponsiveCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? color;
  final double? elevation;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final Gradient? gradient;

  const ResponsiveCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.elevation,
    this.borderRadius,
    this.onTap,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    
    return Container(
      margin: margin ?? ResponsiveUtils.responsivePadding(
        context: context,
        mobilePadding: 8.0,
        tabletPadding: 12.0,
      ),
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? Theme.of(context).cardColor) : null,
        gradient: gradient,
        borderRadius: borderRadius ?? BorderRadius.circular(
          ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 12.0,
            tabletSize: 16.0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 4.0,
              tabletSize: 8.0,
            ),
            offset: Offset(
              0,
              ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 2.0,
                tabletSize: 4.0,
              ),
            ),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius ?? BorderRadius.circular(
            ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 12.0,
              tabletSize: 16.0,
            ),
          ),
          child: Padding(
            padding: padding ?? ResponsiveUtils.responsivePadding(
              context: context,
              mobilePadding: 16.0,
              tabletPadding: 24.0,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
