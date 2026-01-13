import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:badges/badges.dart' as badges;
import 'package:my_app/core/utils/responsive_utils.dart';
import 'package:my_app/core/constants/navigation_constants.dart';
import 'package:my_app/data/models/home_models.dart';
import 'package:my_app/presentation/widgets/responsive_layout.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_grid.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_text.dart';
import 'package:my_app/presentation/widgets/home/banner_carousel.dart';
import 'package:my_app/presentation/widgets/home/feature_card.dart';
import 'package:my_app/presentation/widgets/home/stat_card.dart';
import 'package:my_app/presentation/widgets/home/home_header.dart';

/// 响应式首页
/// 
/// 这个页面展示了 Flutter 响应式设计的最佳实践
/// 
/// 核心功能：
/// 1. 响应式布局：根据屏幕宽度自动切换手机/平板布局
///    - 手机：底部导航栏 + AppBar
///    - 平板：侧边栏 + 主内容区
/// 2. 轮播图：展示 Banner 图片
/// 3. 功能模块：网格布局展示功能入口
/// 4. 数据统计：展示统计卡片
/// 
/// 响应式设计原理：
/// - 使用 ResponsiveUtils 检测设备类型（手机/平板/桌面）
/// - 使用 ResponsiveLayout 切换不同的布局结构
/// - 使用 ResponsiveText、ResponsiveGrid 等组件适配不同屏幕
/// 
/// Flutter Widget 生命周期：
/// 1. createState(): 创建 State 对象
/// 2. initState(): 初始化（只调用一次）
/// 3. build(): 构建 UI（每次 setState 都会调用）
/// 4. dispose(): 清理资源（Widget 销毁时调用）
/// 
/// 学习要点：
/// - StatefulWidget: 有状态的 Widget，可以保存和更新状态
/// - setState(): 通知 Flutter 框架状态已改变，需要重新构建 UI
/// - PageController: 用于控制 PageView 的滚动
/// - ResponsiveUtils: 响应式工具类，用于检测设备类型和计算响应式尺寸
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // PageController 用于控制轮播图的滚动
  // 可以控制滚动到指定页面、监听滚动事件等
  final PageController _pageController = PageController();
  
  // 当前底部导航栏选中的索引
  int _currentIndex = 0;

  // 数据列表
  // 这些数据通常来自 API 或本地存储
  // 这里使用模拟数据（mock data）用于演示
  final List<BannerItem> _bannerItems = BannerItem.defaultItems;
  final List<FeatureItem> _featureItems = FeatureItem.defaultItems;
  final List<StatItem> _statItems = StatItem.defaultItems;

  @override
  void dispose() {
    // dispose 方法在 Widget 销毁时调用
    // 必须在这里释放资源，避免内存泄漏
    // PageController 必须手动释放
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // build 方法是 Widget 的核心方法
    // Flutter 框架会调用这个方法来构建 UI
    // 每次 setState() 被调用时，build 方法会重新执行

    // 检测当前设备是否为手机
    // ResponsiveUtils.isMobile() 根据屏幕宽度判断
    // 通常宽度 < 600 被认为是手机
    final isMobile = ResponsiveUtils.isMobile(context);

    // 初始化 ScreenUtil，用于屏幕适配
    // ScreenUtil 可以根据设计稿尺寸自动计算实际尺寸
    // 手机使用 375x812（iPhone X 尺寸）作为设计尺寸
    // 平板使用 1024x768 作为设计尺寸
    ScreenUtil.init(
      context,
      designSize: isMobile ? const Size(375, 812) : const Size(1024, 768),
    );

    // 使用 ResponsiveLayout 构建响应式布局
    // ResponsiveLayout 会根据设备类型自动切换布局结构
    return ResponsiveLayout(
      // 手机版主体内容
      mobileBody: _buildMobileBody(),
      // 平板版主体内容
      tabletBody: _buildTabletBody(),
      // AppBar（手机显示，平板不显示）
      appBar: _buildAppBar(),
      // 底部导航栏（仅手机显示）
      bottomNavigationBar: isMobile ? _buildBottomNavBar() : null,
      // 侧边栏（仅平板显示）
      drawer: !isMobile ? _buildSidebar() : null,
      // 背景颜色
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    );
  }

  /// 构建 AppBar
  PreferredSizeWidget? _buildAppBar() {
    final isMobile = ResponsiveUtils.isMobile(context);

    if (isMobile) {
      return AppBar(
        title: const Text('首页'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _handleSearch,
          ),
          IconButton(
            icon: badges.Badge(
              badgeContent: const Text('3', style: TextStyle(color: Colors.white, fontSize: 10)),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: _handleNotification,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      );
    }

    return null; // 平板使用自定义头部
  }

  /// 构建手机版主体
  Widget _buildMobileBody() {
    return SingleChildScrollView(
      padding: ResponsiveUtils.responsivePadding(
        context: context,
        mobilePadding: 16.0,
        tabletPadding: 24.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeHeader(isMobile: true),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 16.0,
              tabletSize: 24.0,
            ),
          ),
          _buildBanner(),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 16.0,
              tabletSize: 24.0,
            ),
          ),
          _buildFeatureGrid(),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 16.0,
              tabletSize: 24.0,
            ),
          ),
          _buildStatsCards(isMobile: true),
        ],
      ),
    );
  }

  /// 构建平板版主体
  Widget _buildTabletBody() {
    return SingleChildScrollView(
      padding: ResponsiveUtils.responsivePadding(
        context: context,
        mobilePadding: 16.0,
        tabletPadding: 24.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeHeader(
            isMobile: false,
            onSearchTap: _handleSearch,
            onNotificationTap: _handleNotification,
          ),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 16.0,
              tabletSize: 24.0,
            ),
          ),
          _buildBanner(),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 16.0,
              tabletSize: 24.0,
            ),
          ),
          _buildFeatureGrid(),
          SizedBox(
            height: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 16.0,
              tabletSize: 24.0,
            ),
          ),
          _buildStatsCards(isMobile: false),
        ],
      ),
    );
  }

  /// 构建轮播图
  Widget _buildBanner() {
    return BannerCarousel(
      items: _bannerItems,
      controller: _pageController,
      onItemTap: _handleBannerTap,
    );
  }

  /// 构建功能网格
  Widget _buildFeatureGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ResponsiveSubtitleText('功能模块'),
        SizedBox(
          height: ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 16.0,
            tabletSize: 16.0,
          ),
        ),
        ResponsiveGrid(
          children: _featureItems.asMap().entries.map((entry) {
            return FeatureCard(
              item: entry.value,
              index: entry.key,
              onTap: () => _handleFeatureTap(entry.value),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// 构建统计卡片
  Widget _buildStatsCards({required bool isMobile}) {
    if (isMobile) {
      return Column(
        children: _statItems.asMap().entries.map((entry) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 12.0,
                tabletSize: 12.0,
              ),
            ),
            child: StatCard(
              item: entry.value,
              index: entry.key,
            ),
          );
        }).toList(),
      );
    }

    return Row(
      children: _statItems.asMap().entries.map((entry) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: entry.key < _statItems.length - 1
                  ? ResponsiveUtils.responsiveSize(
                      context: context,
                      mobileSize: 16.0,
                      tabletSize: 16.0,
                    )
                  : 0,
            ),
            child: StatCard(
              item: entry.value,
              index: entry.key,
            ),
          ),
        );
      }).toList(),
    );
  }

  /// 构建底部导航栏
  Widget _buildBottomNavBar() {
    return ResponsiveBottomNavBar(
      currentIndex: _currentIndex,
      onTap: _handleBottomNavTap,
      items: NavigationConstants.bottomNavItems,
    );
  }

  /// 构建侧边栏
  Widget _buildSidebar() {
    return ResponsiveSidebar(
      items: NavigationConstants.sidebarItems,
      selectedIndex: 0,
      onItemSelected: _handleSidebarItemTap,
      header: _buildSidebarHeader(),
      footer: _buildSidebarFooter(),
    );
  }

  /// 构建侧边栏头部
  Widget _buildSidebarHeader() {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSize(
          context: context,
          mobileSize: 24.0,
          tabletSize: 24.0,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.flutter_dash,
            size: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 40.0,
              tabletSize: 40.0,
            ),
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(
            width: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 12.0,
              tabletSize: 12.0,
            ),
          ),
          Text(
            'Flutter App',
            style: TextStyle(
              fontSize: ResponsiveUtils.responsiveFontSize(
                context: context,
                mobileSize: 24.0,
                tabletSize: 24.0,
              ),
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.2, end: 0);
  }

  /// 构建侧边栏底部
  Widget _buildSidebarFooter() {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSize(
          context: context,
          mobileSize: 16.0,
          tabletSize: 16.0,
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 12.0,
            tabletSize: 12.0,
          ),
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 12.0,
              tabletSize: 12.0,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              size: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 20.0,
                tabletSize: 20.0,
              ),
              color: Theme.of(context).colorScheme.primary,
            ),
            SizedBox(
              width: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 8.0,
                tabletSize: 8.0,
              ),
            ),
            Expanded(
              child: Text(
                '版本 1.0.0',
                style: TextStyle(
                  fontSize: ResponsiveUtils.responsiveFontSize(
                    context: context,
                    mobileSize: 12.0,
                    tabletSize: 12.0,
                  ),
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 事件处理
  void _handleSearch() {
    // TODO: 实现搜索功能
  }

  void _handleNotification() {
    // TODO: 实现通知功能
  }

  void _handleBannerTap() {
    // TODO: 实现 Banner 点击
  }

  void _handleFeatureTap(FeatureItem item) {
    // TODO: 实现功能项点击
  }

  void _handleBottomNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
    final route = NavigationConstants.bottomNavItems[index].route;
    if (route != null) {
      context.push(route);
    }
  }

  void _handleSidebarItemTap(int index) {
    final route = NavigationConstants.sidebarItems[index].route;
    if (route != null) {
      context.push(route);
    }
  }
}
