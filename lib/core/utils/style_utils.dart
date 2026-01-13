import 'package:flutter/material.dart';
import 'package:my_app/core/utils/responsive_utils.dart';

/// 样式工具类
class StyleUtils {
  /// 获取标准间距
  static double spacing(BuildContext context, {double mobile = 16.0, double? tablet}) {
    return ResponsiveUtils.responsiveSize(
      context: context,
      mobileSize: mobile,
      tabletSize: tablet ?? mobile * 1.5,
    );
  }

  /// 获取标准圆角
  static double borderRadius(BuildContext context, {double mobile = 12.0, double? tablet}) {
    return ResponsiveUtils.responsiveSize(
      context: context,
      mobileSize: mobile,
      tabletSize: tablet ?? mobile * 1.33,
    );
  }

  /// 获取卡片阴影
  static List<BoxShadow> cardShadow(BuildContext context) {
    final elevation = ResponsiveUtils.isMobile(context) ? 2.0 : 4.0;
    return [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: elevation * 2,
        offset: Offset(0, elevation),
      ),
    ];
  }

  /// 获取渐变背景
  static LinearGradient gradientBackground(Color color) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        color,
        color.withOpacity(0.7),
      ],
    );
  }
}
