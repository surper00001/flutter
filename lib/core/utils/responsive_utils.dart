import 'package:flutter/material.dart';

/// 响应式工具类
/// 用于检测设备类型和提供响应式尺寸计算
class ResponsiveUtils {
  // 断点定义
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 1024.0;

  /// 检测是否为手机
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }

  /// 检测是否为平板
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  /// 检测是否为桌面
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= tabletBreakpoint;
  }

  /// 获取屏幕宽度
  static double screenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// 获取屏幕高度
  static double screenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// 响应式 Padding
  /// 手机返回 mobilePadding，平板返回 tabletPadding
  static EdgeInsets responsivePadding({
    required BuildContext context,
    double mobilePadding = 16.0,
    double? tabletPadding,
    double? desktopPadding,
  }) {
    if (isDesktop(context) && desktopPadding != null) {
      return EdgeInsets.all(desktopPadding);
    }
    if (isTablet(context) && tabletPadding != null) {
      return EdgeInsets.all(tabletPadding);
    }
    return EdgeInsets.all(mobilePadding);
  }

  /// 响应式水平 Padding
  static EdgeInsets responsiveHorizontalPadding({
    required BuildContext context,
    double mobilePadding = 16.0,
    double? tabletPadding,
    double? desktopPadding,
  }) {
    if (isDesktop(context) && desktopPadding != null) {
      return EdgeInsets.symmetric(horizontal: desktopPadding);
    }
    if (isTablet(context) && tabletPadding != null) {
      return EdgeInsets.symmetric(horizontal: tabletPadding);
    }
    return EdgeInsets.symmetric(horizontal: mobilePadding);
  }

  /// 响应式垂直 Padding
  static EdgeInsets responsiveVerticalPadding({
    required BuildContext context,
    double mobilePadding = 16.0,
    double? tabletPadding,
    double? desktopPadding,
  }) {
    if (isDesktop(context) && desktopPadding != null) {
      return EdgeInsets.symmetric(vertical: desktopPadding);
    }
    if (isTablet(context) && tabletPadding != null) {
      return EdgeInsets.symmetric(vertical: tabletPadding);
    }
    return EdgeInsets.symmetric(vertical: mobilePadding);
  }

  /// 响应式字体大小
  static double responsiveFontSize({
    required BuildContext context,
    required double mobileSize,
    double? tabletSize,
    double? desktopSize,
  }) {
    if (isDesktop(context) && desktopSize != null) {
      return desktopSize;
    }
    if (isTablet(context) && tabletSize != null) {
      return tabletSize;
    }
    return mobileSize;
  }

  /// 响应式尺寸
  static double responsiveSize({
    required BuildContext context,
    required double mobileSize,
    double? tabletSize,
    double? desktopSize,
  }) {
    if (isDesktop(context) && desktopSize != null) {
      return desktopSize;
    }
    if (isTablet(context) && tabletSize != null) {
      return tabletSize;
    }
    return mobileSize;
  }

  /// 响应式列数（用于网格布局）
  static int responsiveColumns({
    required BuildContext context,
    int mobileColumns = 1,
    int? tabletColumns,
    int? desktopColumns,
  }) {
    if (isDesktop(context) && desktopColumns != null) {
      return desktopColumns;
    }
    if (isTablet(context) && tabletColumns != null) {
      return tabletColumns;
    }
    return mobileColumns;
  }

  /// 响应式侧边栏宽度
  static double sidebarWidth(BuildContext context) {
    if (isTablet(context)) {
      return 280.0;
    }
    if (isDesktop(context)) {
      return 320.0;
    }
    return 0.0; // 手机不显示侧边栏
  }

  /// 响应式最大内容宽度
  static double maxContentWidth(BuildContext context) {
    if (isDesktop(context)) {
      return 1200.0;
    }
    if (isTablet(context)) {
      return double.infinity;
    }
    return double.infinity;
  }
}
