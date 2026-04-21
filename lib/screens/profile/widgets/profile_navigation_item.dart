import 'package:flutter/material.dart';

/// A reusable Material Design 3 navigation item for the profile page.
///
/// This widget provides a consistent design pattern for navigation items
/// throughout the profile screen, with proper touch targets, semantics,
/// and Material 3 styling.
class ProfileNavigationItem extends StatelessWidget {
  /// The title text displayed in the navigation item
  final String title;

  /// Optional leading icon to display before the title
  final IconData? leadingIcon;

  /// Optional trailing widget (defaults to forward arrow icon)
  final Widget? trailing;

  /// Callback function when the item is tapped
  final VoidCallback onTap;

  /// Background color of the container (defaults to surface color)
  final Color? backgroundColor;

  /// Whether to show a border around the item
  final bool showBorder;

  /// Border color (only used if showBorder is true)
  final Color? borderColor;

  /// Custom icon background color (only used if leadingIcon is provided)
  final Color? iconBackgroundColor;

  /// Custom icon color (only used if leadingIcon is provided)
  final Color? iconColor;

  /// Minimum height for proper touch target (56dp Material Design guideline)
  final double minHeight;

  /// Semantic label for accessibility
  final String? semanticLabel;

  const ProfileNavigationItem({
    super.key,
    required this.title,
    required this.onTap,
    this.leadingIcon,
    this.trailing,
    this.backgroundColor,
    this.showBorder = false,
    this.borderColor,
    this.iconBackgroundColor,
    this.iconColor,
    this.minHeight = 56.0,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Determine background color (use surface from theme if not specified)
    final bgColor = backgroundColor ?? colorScheme.surface;

    // Determine border color if border is shown
    final effectiveBorderColor = showBorder
        ? (borderColor ?? colorScheme.primary.withOpacity(0.3))
        : null;

    return Semantics(
      label: semanticLabel ?? title,
      button: true,
      enabled: true,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: BoxConstraints(minHeight: minHeight),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: effectiveBorderColor != null
                  ? Border.all(color: effectiveBorderColor, width: 1.5)
                  : null,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            child: Row(
              children: [
                // Leading icon with background (if provided)
                if (leadingIcon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconBackgroundColor ??
                          colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      leadingIcon,
                      color: iconColor ?? colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                // Title text
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),

                // Trailing widget (defaults to forward arrow)
                trailing ??
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
