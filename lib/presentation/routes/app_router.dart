import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_app/presentation/screens/home_screen.dart';
import 'package:my_app/presentation/screens/settings_screen.dart';
import 'package:my_app/presentation/screens/permissions_demo_screen.dart';

/// 应用路由配置
/// 
/// 使用 go_router 进行声明式路由管理
/// 
/// 路由说明：
/// - `/`: 首页
/// - `/settings`: 设置页面
/// - `/permissions-demo`: 权限功能演示页面
/// 
/// 使用示例：
/// ```dart
/// // 导航到设置页面
/// context.push('/settings');
/// 
/// // 导航到演示页面
/// context.push('/permissions-demo');
/// ```
class AppRouter {
  static final GoRouter router = GoRouter(
    // 初始路由，应用启动时显示的页面
    initialLocation: '/',
    routes: [
      // 首页路由
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      // 设置页面路由
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      // 权限功能演示页面路由
      GoRoute(
        path: '/permissions-demo',
        name: 'permissions-demo',
        builder: (context, state) => const PermissionsDemoScreen(),
      ),
    ],
    // 错误页面
    // 当路由不存在时，显示这个页面
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('页面未找到: ${state.uri}'),
      ),
    ),
  );
}

