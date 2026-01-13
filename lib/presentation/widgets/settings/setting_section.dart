import 'package:flutter/material.dart';
import 'package:my_app/core/utils/responsive_utils.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_card.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_text.dart';

/// 设置分组组件
class SettingSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool useCard;

  const SettingSection({
    super.key,
    required this.title,
    required this.children,
    this.useCard = false,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);

    if (useCard && !isMobile) {
      return ResponsiveCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveText(
              title,
              mobileFontSize: 18.0,
              tabletFontSize: 20.0,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(
              height: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 16.0,
                tabletSize: 16.0,
              ),
            ),
            ...children.expand((child) => [
                  child,
                  if (children.indexOf(child) < children.length - 1) const Divider(),
                ]),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 16.0,
              tabletSize: 24.0,
            ),
            bottom: ResponsiveUtils.responsiveSize(
              context: context,
              mobileSize: 8.0,
              tabletSize: 12.0,
            ),
          ),
          child: ResponsiveText(
            title,
            mobileFontSize: 14.0,
            tabletFontSize: 16.0,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
          ),
        ),
        ...children,
      ],
    );
  }
}
