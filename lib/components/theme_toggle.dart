import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/theme_provider.dart';
import '../config/theme.dart';

class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return PopupMenuButton<ThemeMode>(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDarkMode ? AppTheme.darkCardColor : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDarkMode ? AppTheme.darkBorderColor : AppTheme.borderColor,
            width: 1,
          ),
        ),
        child: Icon(
          _getThemeIcon(themeState.themeMode),
          size: 20,
          color: isDarkMode ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
        ),
      ),
      onSelected: (ThemeMode themeMode) {
        ref.read(themeProvider.notifier).setThemeMode(themeMode);
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem(
          value: ThemeMode.light,
          child: Row(
            children: [
              Icon(
                Icons.light_mode,
                color: themeState.themeMode == ThemeMode.light 
                    ? AppTheme.primaryColor 
                    : (isDarkMode ? AppTheme.darkTextSecondary : AppTheme.textSecondary),
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'Light Mode',
                style: GoogleFonts.inter(
                  color: themeState.themeMode == ThemeMode.light 
                      ? AppTheme.primaryColor 
                      : (isDarkMode ? AppTheme.darkTextPrimary : AppTheme.textPrimary),
                  fontWeight: themeState.themeMode == ThemeMode.light 
                      ? FontWeight.w600 
                      : FontWeight.normal,
                ),
              ),
              if (themeState.themeMode == ThemeMode.light) ...[
                const Spacer(),
                Icon(
                  Icons.check,
                  color: AppTheme.primaryColor,
                  size: 16,
                ),
              ],
            ],
          ),
        ),
        PopupMenuItem(
          value: ThemeMode.dark,
          child: Row(
            children: [
              Icon(
                Icons.dark_mode,
                color: themeState.themeMode == ThemeMode.dark 
                    ? AppTheme.primaryColor 
                    : (isDarkMode ? AppTheme.darkTextSecondary : AppTheme.textSecondary),
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'Dark Mode',
                style: GoogleFonts.inter(
                  color: themeState.themeMode == ThemeMode.dark 
                      ? AppTheme.primaryColor 
                      : (isDarkMode ? AppTheme.darkTextPrimary : AppTheme.textPrimary),
                  fontWeight: themeState.themeMode == ThemeMode.dark 
                      ? FontWeight.w600 
                      : FontWeight.normal,
                ),
              ),
              if (themeState.themeMode == ThemeMode.dark) ...[
                const Spacer(),
                Icon(
                  Icons.check,
                  color: AppTheme.primaryColor,
                  size: 16,
                ),
              ],
            ],
          ),
        ),
        PopupMenuItem(
          value: ThemeMode.system,
          child: Row(
            children: [
              Icon(
                Icons.settings_system_daydream,
                color: themeState.themeMode == ThemeMode.system 
                    ? AppTheme.primaryColor 
                    : (isDarkMode ? AppTheme.darkTextSecondary : AppTheme.textSecondary),
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'System',
                style: GoogleFonts.inter(
                  color: themeState.themeMode == ThemeMode.system 
                      ? AppTheme.primaryColor 
                      : (isDarkMode ? AppTheme.darkTextPrimary : AppTheme.textPrimary),
                  fontWeight: themeState.themeMode == ThemeMode.system 
                      ? FontWeight.w600 
                      : FontWeight.normal,
                ),
              ),
              if (themeState.themeMode == ThemeMode.system) ...[
                const Spacer(),
                Icon(
                  Icons.check,
                  color: AppTheme.primaryColor,
                  size: 16,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  IconData _getThemeIcon(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
      return Icons.settings_system_daydream;
    }
  }
}

class ThemeToggleSwitch extends ConsumerWidget {
  const ThemeToggleSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.darkCardColor : AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDarkMode ? AppTheme.darkBorderColor : AppTheme.borderColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildThemeButton(
            context: context,
            ref: ref,
            icon: Icons.light_mode,
            themeMode: ThemeMode.light,
            isActive: themeState.themeMode == ThemeMode.light,
          ),
          const SizedBox(width: 4),
          _buildThemeButton(
            context: context,
            ref: ref,
            icon: Icons.dark_mode,
            themeMode: ThemeMode.dark,
            isActive: themeState.themeMode == ThemeMode.dark,
          ),
          const SizedBox(width: 4),
          _buildThemeButton(
            context: context,
            ref: ref,
            icon: Icons.settings_system_daydream,
            themeMode: ThemeMode.system,
            isActive: themeState.themeMode == ThemeMode.system,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeButton({
    required BuildContext context,
    required WidgetRef ref,
    required IconData icon,
    required ThemeMode themeMode,
    required bool isActive,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => ref.read(themeProvider.notifier).setThemeMode(themeMode),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isActive 
              ? AppTheme.primaryColor 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isActive 
              ? Colors.white 
              : (isDarkMode ? AppTheme.darkTextSecondary : AppTheme.textSecondary),
        ),
      ),
    );
  }
}
