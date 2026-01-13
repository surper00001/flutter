import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_app/core/utils/responsive_utils.dart';

/// 响应式布局组件
/// 根据屏幕宽度自动切换手机/平板布局
class ResponsiveLayout extends StatelessWidget {
  final Widget mobileBody;
  final Widget? tabletBody;
  final Widget? desktopBody;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final Widget? endDrawer;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  const ResponsiveLayout({
    super.key,
    required this.mobileBody,
    this.tabletBody,
    this.desktopBody,
    this.appBar,
    this.bottomNavigationBar,
    this.drawer,
    this.endDrawer,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final isTablet = ResponsiveUtils.isTablet(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    // 手机布局：底部导航栏 + AppBar
    if (isMobile) {
      return Scaffold(
        appBar: appBar,
        body: mobileBody,
        bottomNavigationBar: bottomNavigationBar,
        drawer: drawer,
        endDrawer: endDrawer,
        backgroundColor: backgroundColor,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
      );
    }

    // 平板/桌面布局：侧边栏 + 主内容区
    final body = tabletBody ?? desktopBody ?? mobileBody;
    
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Row(
        children: [
          // 侧边栏（平板/桌面）
          if (drawer != null) drawer!,
          // 主内容区
          Expanded(
            child: Column(
              children: [
                // 顶部 AppBar（如果需要）
                if (appBar != null)
                  PreferredSize(
                    preferredSize: appBar!.preferredSize,
                    child: appBar!,
                  ),
                // 内容
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
    );
  }
}

/// 响应式侧边栏组件
class ResponsiveSidebar extends StatelessWidget {
  final List<SidebarItem> items;
  final int selectedIndex;
  final ValueChanged<int>? onItemSelected;
  final Widget? header;
  final Widget? footer;

  const ResponsiveSidebar({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.onItemSelected,
    this.header,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ResponsiveUtils.sidebarWidth(context),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // 头部
          if (header != null) header!,
          // 菜单项
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = selectedIndex == index;
                
                return ListTile(
                  leading: Icon(
                    item.icon,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).iconTheme.color,
                  ),
                  title: Text(item.title),
                  selected: isSelected,
                  onTap: () => onItemSelected?.call(index),
                  selectedTileColor: Theme.of(context)
                      .colorScheme
                      .primary
                      .withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              },
            ),
          ),
          // 底部
          if (footer != null) footer!,
        ],
      ),
    );
  }
}

/// 侧边栏菜单项
class SidebarItem {
  final String title;
  final IconData icon;
  final String? route;

  const SidebarItem({
    required this.title,
    required this.icon,
    this.route,
  });
}

/// 响应式底部导航栏组件
class ResponsiveBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final List<BottomNavItem> items;

  const ResponsiveBottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      items: items.map((item) {
        return BottomNavigationBarItem(
          icon: Icon(item.icon),
          label: item.label,
        );
      }).toList(),
    );
  }
}

/// 底部导航栏菜单项
class BottomNavItem {
  final String label;
  final IconData icon;
  final String? route;

  const BottomNavItem({
    required this.label,
    required this.icon,
    this.route,
  });
}
