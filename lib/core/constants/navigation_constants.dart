import 'package:flutter/material.dart';
import 'package:my_app/presentation/widgets/responsive_layout.dart';

/// 导航菜单常量
class NavigationConstants {
  /// 底部导航栏菜单项
  static const List<BottomNavItem> bottomNavItems = [
    BottomNavItem(label: '首页', icon: Icons.home, route: '/'),
    BottomNavItem(label: '发现', icon: Icons.explore, route: '/explore'),
    BottomNavItem(label: '消息', icon: Icons.message, route: '/message'),
    BottomNavItem(label: '我的', icon: Icons.person, route: '/profile'),
  ];

  /// 侧边栏菜单项
  static const List<SidebarItem> sidebarItems = [
    SidebarItem(title: '首页', icon: Icons.home, route: '/'),
    SidebarItem(title: '仪表盘', icon: Icons.dashboard, route: '/dashboard'),
    SidebarItem(title: '通知', icon: Icons.notifications, route: '/notifications'),
    SidebarItem(title: '设置', icon: Icons.settings, route: '/settings'),
    SidebarItem(title: '个人中心', icon: Icons.person, route: '/profile'),
  ];
}
