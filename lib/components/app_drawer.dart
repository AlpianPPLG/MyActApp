import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/activity_provider.dart';
import '../providers/theme_provider.dart';
import '../components/main_bottom_nav.dart';
import '../components/theme_toggle.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final activityState = ref.watch(activityProvider);
    final user = authState.user;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
              ),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                user?.username[0].toUpperCase() ?? 'U',
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
            accountName: Text(
              user?.fullName ?? user?.username ?? 'User',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            accountEmail: Text(user?.email ?? ''),
          ),
          
          // Activity Statistics
          Container(
            margin: const EdgeInsets.all(AppTheme.spacingMd),
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Column(
              children: [
                Text(
                  'Activity Statistics',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingSm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(
                      icon: Icons.event_note,
                      count: '${activityState.activities.length}',
                      label: 'Activities',
                    ),
                    _StatItem(
                      icon: Icons.today,
                      count: '${_getTodayActivitiesCount(activityState.activities)}',
                      label: 'Today',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Quick Navigation
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              ref.read(bottomNavIndexProvider.notifier).state = 0;
            },
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('Categories'),
            onTap: () {
              Navigator.pop(context);
              ref.read(bottomNavIndexProvider.notifier).state = 1;
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle),
            title: const Text('Add Activity'),
            onTap: () {
              Navigator.pop(context);
              ref.read(bottomNavIndexProvider.notifier).state = 2;
            },
          ),
          ListTile(
            leading: const Icon(Icons.label),
            title: const Text('Tags'),
            onTap: () {
              Navigator.pop(context);
              ref.read(bottomNavIndexProvider.notifier).state = 3;
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              ref.read(bottomNavIndexProvider.notifier).state = 4;
            },
          ),
          
          const Divider(),
          
          // Theme Toggle
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd, vertical: AppTheme.spacingSm),
            child: Row(
              children: [
                Icon(
                  Icons.palette,
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? AppTheme.darkTextPrimary 
                      : AppTheme.textPrimary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Theme',
                    style: GoogleFonts.inter(
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? AppTheme.darkTextPrimary 
                          : AppTheme.textPrimary,
                    ),
                  ),
                ),
                const ThemeToggleSwitch(),
              ],
            ),
          ),
          
          const Divider(),
          
          // Settings & Actions
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              _showSettingsDialog(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              Navigator.pop(context);
              _showAboutDialog(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Refresh Data'),
            onTap: () async {
              Navigator.pop(context);
              await ref.read(activityProvider.notifier).loadActivities();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data refreshed!')),
                );
              }
            },
          ),
          
          const Divider(),
          
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.errorColor),
            title: const Text('Logout', style: TextStyle(color: AppTheme.errorColor)),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                await ref.read(authProvider.notifier).logout();
              }
            },
          ),
        ],
      ),
    );
  }

  int _getTodayActivitiesCount(List activities) {
    final today = DateTime.now();
    return activities.where((activity) {
      final activityDate = activity.createdAt;
      return activityDate.year == today.year &&
             activityDate.month == today.month &&
             activityDate.day == today.day;
    }).length;
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final themeState = ref.watch(themeProvider);
          
          return AlertDialog(
            title: const Text('Settings'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('Theme Mode'),
                  subtitle: Text(_getThemeModeText(themeState.themeMode)),
                  trailing: const Icon(Icons.arrow_drop_down),
                  onTap: () {
                    Navigator.pop(context);
                    _showThemeModeDialog(context, ref);
                  },
                ),
                if (!themeState.isSystemMode) ...[
                  SwitchListTile(
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Enable dark theme'),
                    value: themeState.isDarkMode,
                    onChanged: (value) {
                      ref.read(themeProvider.notifier).setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
                    },
                    secondary: Icon(
                      themeState.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                    ),
                  ),
                ],
                const Divider(),
                SwitchListTile(
                  title: const Text('Notifications'),
                  value: true, // TODO: Connect to notification provider
                  onChanged: (value) {
                    // TODO: Implement notification settings
                  },
                  secondary: const Icon(Icons.notifications),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showThemeModeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final themeState = ref.watch(themeProvider);
          
          return AlertDialog(
            title: const Text('Theme Settings'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Choose Theme Mode',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                RadioListTile<ThemeMode>(
                  title: const Text('Light Mode'),
                  subtitle: const Text('Always use light theme'),
                  value: ThemeMode.light,
                  groupValue: themeState.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(themeProvider.notifier).setThemeMode(value);
                      Navigator.pop(context);
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Always use dark theme'),
                  value: ThemeMode.dark,
                  groupValue: themeState.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(themeProvider.notifier).setThemeMode(value);
                      Navigator.pop(context);
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Follow System'),
                  subtitle: const Text('Automatically follow device settings'),
                  value: ThemeMode.system,
                  groupValue: themeState.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(themeProvider.notifier).setThemeMode(value);
                      Navigator.pop(context);
                    }
                  },
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Quick Toggle',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? AppTheme.darkTextSecondary 
                        : AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.read(themeProvider.notifier).setThemeMode(ThemeMode.light);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.light_mode, size: 16),
                      label: const Text('Light'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeState.themeMode == ThemeMode.light 
                            ? AppTheme.primaryColor 
                            : (Theme.of(context).brightness == Brightness.dark 
                                ? AppTheme.darkCardColor 
                                : AppTheme.surfaceColor),
                        foregroundColor: themeState.themeMode == ThemeMode.light 
                            ? Colors.white 
                            : (Theme.of(context).brightness == Brightness.dark 
                                ? AppTheme.darkTextPrimary 
                                : AppTheme.textPrimary),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.read(themeProvider.notifier).setThemeMode(ThemeMode.dark);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.dark_mode, size: 16),
                      label: const Text('Dark'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeState.themeMode == ThemeMode.dark 
                            ? AppTheme.primaryColor 
                            : (Theme.of(context).brightness == Brightness.dark 
                                ? AppTheme.darkCardColor 
                                : AppTheme.surfaceColor),
                        foregroundColor: themeState.themeMode == ThemeMode.dark 
                            ? Colors.white 
                            : (Theme.of(context).brightness == Brightness.dark 
                                ? AppTheme.darkTextPrimary 
                                : AppTheme.textPrimary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getThemeModeText(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'Follow System';
    }
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'My Activity App',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 My Activity App',
      children: [
        const Text('Track your daily activities and improve your productivity.'),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String count;
  final String label;

  const _StatItem({
    required this.icon,
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 24),
        const SizedBox(height: 4),
        Text(
          count,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
