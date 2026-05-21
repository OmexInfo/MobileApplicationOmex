import 'package:flutter/material.dart';

/// Full-width primary CTA using theme [FilledButtonTheme]. Supports loading state.
class AppFilledButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final double height;
  final Widget? icon; // 👈 Widget instead of IconData
  final double? elevation;

  const AppFilledButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.fullWidth = true,
    this.height = 52,
    this.icon,
    this.elevation,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final child = isLoading
        ? SizedBox(
      width: 24,
      height: 24,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: Theme.of(context).colorScheme.onPrimary,
      ),
    )
        : icon != null
        ? Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        icon!, // 👈 render directly, no wrapping needed
        const SizedBox(width: 8),
        Text(label),
      ],
    )
        : Text(label);

    final ButtonStyle? mergedStyle = elevation != null
        ? Theme.of(context).filledButtonTheme.style?.merge(
      FilledButton.styleFrom(elevation: elevation),
    )
        : null;

    Widget button = FilledButton(
      onPressed: effectiveOnPressed,
      style: mergedStyle,
      child: child,
    );

    if (!fullWidth) return SizedBox(height: height, child: button);
    return SizedBox(width: double.infinity, height: height, child: button);
  }
}

/// Secondary / cancel-style action; uses theme [OutlinedButtonTheme].
class AppOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool fullWidth;
  final double height;
  final Widget? icon;
  final Color? backgroundColor;

  const AppOutlinedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.fullWidth = true,
    this.height = 50,
    this.icon,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final child = icon != null
        ? Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        icon!, // 👈 render directly
        const SizedBox(width: 8),
        Text(label),
      ],
    )
        : Text(label);

    final ButtonStyle? mergedOutlined = backgroundColor != null
        ? Theme.of(context).outlinedButtonTheme.style?.merge(
      OutlinedButton.styleFrom(backgroundColor: backgroundColor),
    )
        : null;

    Widget button = OutlinedButton(
      onPressed: onPressed,
      style: mergedOutlined,
      child: child,
    );

    if (!fullWidth) return SizedBox(height: height, child: button);
    return SizedBox(width: double.infinity, height: height, child: button);
  }
}