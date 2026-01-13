import 'package:flutter/material.dart';
import 'package:my_app/core/utils/responsive_utils.dart';

/// 响应式网格组件
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double? crossAxisSpacing;
  final double? mainAxisSpacing;
  final double? childAspectRatio;
  final EdgeInsets? padding;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.crossAxisSpacing,
    this.mainAxisSpacing,
    this.childAspectRatio,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final columns = ResponsiveUtils.responsiveColumns(
      context: context,
      mobileColumns: 2,
      tabletColumns: 3,
      desktopColumns: 4,
    );

    return Padding(
      padding: padding ?? ResponsiveUtils.responsivePadding(
        context: context,
        mobilePadding: 16.0,
        tabletPadding: 24.0,
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: crossAxisSpacing ?? ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 12.0,
            tabletSize: 16.0,
          ),
          mainAxisSpacing: mainAxisSpacing ?? ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 12.0,
            tabletSize: 16.0,
          ),
          childAspectRatio: childAspectRatio ?? ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 0.85,
            tabletSize: 0.9,
          ),
        ),
        itemCount: children.length,
        itemBuilder: (context, index) => children[index],
      ),
    );
  }
}
