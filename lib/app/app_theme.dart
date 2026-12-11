import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData get light => _decorate(YellowTheme.light);

  static ThemeData get dark => _decorate(YellowTheme.dark);

  static ThemeData _decorate(ThemeData base) {
    final scheme = base.colorScheme;
    final isDark = base.brightness == Brightness.dark;
    final border = isDark ? YellowColors.darkOutline : YellowColors.neutral200;
    final surface = scheme.surface;
    final accent = isDark ? YellowColors.yellow500 : YellowColors.blue700;

    return base.copyWith(
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: YellowTypography.title3.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? YellowColors.darkSurface : YellowColors.blue900,
        contentTextStyle: YellowTypography.body.copyWith(color: Colors.white),
        actionTextColor: YellowColors.yellow500,
        elevation: 8,
        insetPadding: const EdgeInsets.all(YellowSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YellowSpacing.radiusMd),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YellowSpacing.radiusXl),
        ),
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(YellowSpacing.radiusXl),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surface,
        selectedColor: YellowColors.yellow500,
        secondarySelectedColor: YellowColors.yellow500,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YellowSpacing.radiusMd),
        ),
        labelStyle: YellowTypography.bodyBold.copyWith(
          color: scheme.onSurface,
        ),
        secondaryLabelStyle: YellowTypography.bodyBold.copyWith(
          color: YellowColors.blue900,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: YellowSpacing.md,
          vertical: YellowSpacing.sm,
        ),
        showCheckmark: false,
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: YellowTypography.bodyBold,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(YellowSpacing.radiusSm),
          ),
        ),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: YellowSpacing.md,
          vertical: YellowSpacing.xs,
        ),
        iconColor: isDark ? YellowColors.yellow500 : YellowColors.blue700,
      ),
    );
  }
}
