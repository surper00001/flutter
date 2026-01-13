import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:my_app/config/theme_config.dart';
import 'package:my_app/presentation/providers/app_provider.dart';
import 'package:my_app/presentation/routes/app_router.dart';

/// 应用主入口 Widget
/// 
/// 这个类是整个 Flutter 应用的根 Widget
/// 它负责：
/// 1. 配置全局状态管理（Provider）
/// 2. 配置主题（亮色/暗色）
/// 3. 配置路由（页面导航）
/// 
/// Flutter Widget 树结构：
/// ```
/// App (StatelessWidget)
///   └─ MultiProvider (状态管理)
///       └─ Consumer<AppProvider> (监听状态变化)
///           └─ MaterialApp.router (Material Design 应用)
///               └─ Router (路由管理)
///                   └─ 各个页面 (HomeScreen, SettingsScreen 等)
/// ```
/// 
/// 学习要点：
/// - StatelessWidget: 无状态 Widget，不会自己改变，只能通过父 Widget 重建
/// - Provider: 状态管理方案，用于在 Widget 树中共享数据
/// - MaterialApp.router: 使用声明式路由的 Material Design 应用
/// - Theme: 应用的主题配置，包括颜色、字体、组件样式等
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider 用于提供多个 Provider
    // 这里只提供了一个 AppProvider，用于管理应用级别的状态（如主题模式）
    return MultiProvider(
      providers: [
        // ChangeNotifierProvider 用于提供可监听的状态对象
        // AppProvider 继承自 ChangeNotifier，当状态改变时会通知监听者
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: Consumer<AppProvider>(
        // Consumer 用于监听 Provider 的状态变化
        // 当 AppProvider 的状态改变时，builder 会重新执行，UI 会更新
        builder: (context, appProvider, child) {
          // MaterialApp.router 是使用声明式路由的 Material Design 应用
          // 它提供了 Material Design 的视觉风格和组件
          return MaterialApp.router(
            // 应用标题，用于系统任务管理器等场景
            title: 'My App',
            // 在调试模式下不显示右上角的调试横幅
            debugShowCheckedModeBanner: false,
            // 亮色主题配置
            // ThemeConfig.lightTheme 定义了亮色模式下的颜色、字体等
            theme: ThemeConfig.lightTheme,
            // 暗色主题配置
            // ThemeConfig.darkTheme 定义了暗色模式下的颜色、字体等
            darkTheme: ThemeConfig.darkTheme,
            // 当前主题模式
            // appProvider.themeMode 可能是 ThemeMode.light、ThemeMode.dark 或 ThemeMode.system
            // ThemeMode.system 表示跟随系统设置
            themeMode: appProvider.themeMode,
            // 路由配置
            // AppRouter.router 是使用 go_router 配置的路由
            // 它定义了应用的所有页面和导航规则
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
