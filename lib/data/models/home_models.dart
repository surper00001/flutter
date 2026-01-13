import 'package:flutter/material.dart';

/// Banner 数据模型
class BannerItem {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  const BannerItem({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  /// 默认 Banner 数据
  static List<BannerItem> get defaultItems => [
        const BannerItem(
          title: '欢迎使用 Flutter',
          subtitle: '跨平台开发框架',
          color: Colors.blue,
          icon: Icons.flutter_dash,
        ),
        const BannerItem(
          title: '强大的 UI 组件',
          subtitle: '丰富的组件库',
          color: Colors.purple,
          icon: Icons.widgets,
        ),
        const BannerItem(
          title: '流畅的动画效果',
          subtitle: '精美的用户体验',
          color: Colors.orange,
          icon: Icons.animation,
        ),
      ];
}

/// 功能项数据模型
class FeatureItem {
  final String title;
  final IconData icon;
  final Color color;
  final int count;

  const FeatureItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.count,
  });

  /// 默认功能项数据
  static List<FeatureItem> get defaultItems => [
        const FeatureItem(
          title: '网络请求',
          icon: Icons.cloud,
          color: Colors.blue,
          count: 12,
        ),
        const FeatureItem(
          title: '本地存储',
          icon: Icons.storage,
          color: Colors.green,
          count: 8,
        ),
        const FeatureItem(
          title: '蓝牙功能',
          icon: Icons.bluetooth,
          color: Colors.blueAccent,
          count: 5,
        ),
        const FeatureItem(
          title: '文件管理',
          icon: Icons.folder,
          color: Colors.orange,
          count: 20,
        ),
        const FeatureItem(
          title: '图片处理',
          icon: Icons.image,
          color: Colors.pink,
          count: 15,
        ),
        const FeatureItem(
          title: '数据分析',
          icon: Icons.analytics,
          color: Colors.purple,
          count: 3,
        ),
      ];
}

/// 统计项数据模型
class StatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  /// 默认统计项数据
  static List<StatItem> get defaultItems => [
        const StatItem(
          title: '总访问量',
          value: '12,345',
          icon: Icons.trending_up,
          color: Colors.green,
        ),
        const StatItem(
          title: '活跃用户',
          value: '8,901',
          icon: Icons.people,
          color: Colors.blue,
        ),
        const StatItem(
          title: '数据存储',
          value: '2.5 GB',
          icon: Icons.storage,
          color: Colors.orange,
        ),
      ];
}
