import 'package:flutter/material.dart';
import 'package:my_app/core/utils/responsive_utils.dart';

/// 响应式文本组件
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? mobileFontSize;
  final double? tabletFontSize;
  final double? desktopFontSize;
  final FontWeight? fontWeight;
  final Color? color;

  const ResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.mobileFontSize,
    this.tabletFontSize,
    this.desktopFontSize,
    this.fontWeight,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = ResponsiveUtils.responsiveFontSize(
      context: context,
      mobileSize: mobileFontSize ?? 14.0,
      tabletSize: tabletFontSize,
      desktopSize: desktopFontSize,
    );

    return Text(
      text,
      style: (style ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// 响应式标题文本
class ResponsiveTitleText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final Color? color;

  const ResponsiveTitleText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveText(
      text,
      mobileFontSize: 20.0,
      tabletFontSize: 28.0,
      desktopFontSize: 32.0,
      fontWeight: FontWeight.bold,
      style: style,
      textAlign: textAlign,
      color: color,
    );
  }
}

/// 响应式副标题文本
class ResponsiveSubtitleText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final Color? color;

  const ResponsiveSubtitleText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveText(
      text,
      mobileFontSize: 16.0,
      tabletFontSize: 20.0,
      desktopFontSize: 24.0,
      fontWeight: FontWeight.w600,
      style: style,
      textAlign: textAlign,
      color: color,
    );
  }
}
