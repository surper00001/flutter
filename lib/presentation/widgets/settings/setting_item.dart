import 'package:flutter/material.dart';
import 'package:my_app/core/utils/responsive_utils.dart';
import 'package:my_app/presentation/widgets/responsive/responsive_text.dart';

/// 设置项组件
class SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const SettingItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);

    if (isMobile) {
      return ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: ResponsiveText(
          title,
          mobileFontSize: 16.0,
          tabletFontSize: 18.0,
          fontWeight: FontWeight.w500,
        ),
        subtitle:                     ResponsiveText(
                    subtitle,
                    mobileFontSize: 14.0,
                    tabletSize: 14.0,
                    color: Colors.grey[600],
                  ),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: ResponsiveUtils.responsiveSize(
            context: context,
            mobileSize: 12.0,
            tabletSize: 12.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 24.0,
                tabletSize: 24.0,
              ),
            ),
            SizedBox(
              width: ResponsiveUtils.responsiveSize(
                context: context,
                mobileSize: 16.0,
                tabletSize: 16.0,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ResponsiveText(
                    title,
                    mobileFontSize: 16.0,
                    tabletFontSize: 18.0,
                    fontWeight: FontWeight.w500,
                  ),
                  SizedBox(
                    height: ResponsiveUtils.responsiveSize(
                      context: context,
                      mobileSize: 4.0,
                      tabletSize: 4.0,
                    ),
                  ),
                  ResponsiveText(
                    subtitle,
                    mobileFontSize: 14.0,
                    tabletSize: 14.0,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
            trailing ?? Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
