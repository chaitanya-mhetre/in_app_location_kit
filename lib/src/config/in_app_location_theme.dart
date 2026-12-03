import 'package:flutter/material.dart';

/// Visual defaults for bundled widgets — fully overridable.
class InAppLocationTheme {
  const InAppLocationTheme({
    this.primaryColor,
    this.scaffoldBackgroundColor,
    this.dialogBackgroundColor,
    this.errorColor,
    this.fontFamily,
    this.buttonBorderRadius = 12,
    this.dialogBorderRadius = 16,
    this.elevatedButtonPadding = const EdgeInsets.symmetric(vertical: 16),
    this.titleStyle,
    this.bodyStyle,
    this.illustration,
    this.permissionScreenBuilder,
    this.loadingIndicatorBuilder,
  });

  final Color? primaryColor;
  final Color? scaffoldBackgroundColor;
  final Color? dialogBackgroundColor;
  final Color? errorColor;
  final String? fontFamily;
  final double buttonBorderRadius;
  final double dialogBorderRadius;
  final EdgeInsets elevatedButtonPadding;
  final TextStyle? titleStyle;
  final TextStyle? bodyStyle;

  /// Replaces the default hero illustration on [InAppLocationPermissionScreen].
  final Widget? illustration;

  /// Wrap the entire permission screen (e.g. SafeArea, branding header).
  final Widget Function(BuildContext context, Widget child)?
      permissionScreenBuilder;

  /// Custom loading indicator for buttons and full-screen states.
  final Widget Function(BuildContext context)? loadingIndicatorBuilder;

  ThemeData mergeWith(ThemeData base) {
    final primary = primaryColor ?? base.colorScheme.primary;
    final textTheme = fontFamily != null
        ? base.textTheme.apply(fontFamily: fontFamily)
        : base.textTheme;
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: primary,
        error: errorColor ?? base.colorScheme.error,
      ),
      scaffoldBackgroundColor:
          scaffoldBackgroundColor ?? base.scaffoldBackgroundColor,
      textTheme: textTheme,
      dialogTheme: base.dialogTheme.copyWith(
        backgroundColor:
            dialogBackgroundColor ?? base.dialogTheme.backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dialogBorderRadius),
        ),
      ),
    );
  }

  ButtonStyle elevatedButtonStyle(ThemeData theme) {
    return ElevatedButton.styleFrom(
      backgroundColor: primaryColor ?? theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
      padding: elevatedButtonPadding,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(buttonBorderRadius),
      ),
    );
  }

  ButtonStyle filledButtonStyle(ThemeData theme) {
    return FilledButton.styleFrom(
      backgroundColor: primaryColor ?? theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(buttonBorderRadius),
      ),
    );
  }

  ButtonStyle outlinedButtonStyle(ThemeData theme) {
    return OutlinedButton.styleFrom(
      padding: elevatedButtonPadding,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(buttonBorderRadius),
      ),
    );
  }
}
