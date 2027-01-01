import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/shared/application/crash_providers.dart';
import 'package:field_sync/core/config/api_config.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/application/app_version_provider.dart';
import 'package:field_sync/shared/application/auth_session_provider.dart';
import 'package:field_sync/shared/application/settings_provider.dart';
import 'package:field_sync/shared/domain/models/user_session.dart';
import 'package:field_sync/shared/widgets/confirm_dialog.dart';
import 'package:field_sync/shared/domain/models/app_settings.dart';
import 'package:field_sync/features/settings_auth/presentation/widgets/settings_section.dart';
import 'package:field_sync/features/settings_auth/presentation/widgets/settings_tile.dart';
import 'package:field_sync/core/theme/app_palette.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider).value;
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                _buildProfileCard(context, user),
                const SizedBox(height: AppSpacing.lg),

                SettingsSection(
                  title: 'Synchronization',
                  children: [
                    SettingsTile(
                      icon: Icons.wifi_off_rounded,
                      title: 'Offline Mode',
                      subtitle: 'Force manual synchronization only',
                      trailing: Switch.adaptive(
                        value: settings.isOfflineMode,
                        onChanged: (val) => ref
                            .read(settingsProvider.notifier)
                            .toggleOfflineMode(val),
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.wifi_rounded,
                      title: 'Sync Over Wi-Fi Only',
                      subtitle: 'Save cellular data bandwidth',
                      trailing: Switch.adaptive(
                        value: settings.syncOverWifiOnly,
                        onChanged: (val) => ref
                            .read(settingsProvider.notifier)
                            .toggleWifiOnly(val),
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.history_rounded,
                      title: 'Data Retention',
                      subtitle:
                          'Keep uploaded records for ${settings.retentionDays} days',
                      onTap: () => _showRetentionDialog(
                        context,
                        ref,
                        settings.retentionDays,
                      ),
                    ),
                  ],
                ),

                SettingsSection(
                  title: 'Appearance',
                  children: [
                    SettingsTile(
                      icon: Icons.dark_mode_outlined,
                      title: 'Theme',
                      subtitle: _themeName(settings.themeMode),
                      onTap: () =>
                          _showThemeDialog(context, ref, settings.themeMode),
                    ),
                  ],
                ),

                SettingsSection(
                  title: 'Notifications',
                  children: [
                    SettingsTile(
                      icon: Icons.notifications_active_rounded,
                      title: 'Enable Notifications',
                      subtitle: 'Sync alerts and project updates',
                      trailing: Switch.adaptive(
                        value: settings.enableNotifications,
                        onChanged: (val) => ref
                            .read(settingsProvider.notifier)
                            .toggleNotifications(val),
                      ),
                    ),
                  ],
                ),

                SettingsSection(
                  title: 'App Details',
                  children: [
                    SettingsTile(
                      icon: Icons.dns_outlined,
                      title: 'Server',
                      subtitle: ApiConfig.baseUrl.isEmpty
                          ? 'Not set in this build'
                          : ApiConfig.baseUrl,
                    ),
                    SettingsTile(
                      icon: Icons.code_rounded,
                      title: 'App Version',
                      trailing: Text(ref.watch(appVersionProvider).value ?? ''),
                    ),
                    // Only in builds made to check crash reporting.
                    if (const bool.fromEnvironment('CRASH_TEST'))
                      SettingsTile(
                        icon: Icons.bug_report_outlined,
                        title: 'Send test crash',
                        subtitle: ref.watch(crashReporterProvider).isEnabled
                            ? 'Closes the app; reopen it to send'
                            : 'Crash reporting is not set up in this build',
                        onTap: () => ref.read(crashReporterProvider).crash(),
                      ),
                    SettingsTile(
                      icon: Icons.description_outlined,
                      title: 'Legal & Licenses',
                      onTap: () => showLicensePage(context: context),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xl),
                _buildSignOutButton(context, ref),
                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
    );
  }

  Widget _buildProfileCard(BuildContext context, UserSession user) {
    return Card(
      elevation: 0,
      color: context.colors.primary.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.radiusLg,
        side: BorderSide(color: context.colors.primary.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.primary, width: 2),
              ),
              child: CircleAvatar(
                radius: 32,
                backgroundColor: context.colors.surface,
                child: Text(
                  user.name[0],
                  style: TextStyle(
                    color: context.colors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user.email,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignOutButton(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => _signOut(context, ref),
        icon: const Icon(Icons.logout_rounded),
        label: const Text(
          'Sign Out',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: context.colors.failed,
          foregroundColor: context.colors.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.radiusMd,
          ),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final session = ref.read(authSessionProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final unsent = await session.unsentCount();
      if (!context.mounted) return;
      final confirmed = await confirmAction(
        context,
        title: 'Sign out?',
        message: unsent == 0
            ? 'This account\'s data will be removed from this phone.'
            : '$unsent entries have not uploaded. Signing out permanently '
                  'deletes them.',
        confirmLabel: unsent == 0 ? 'Sign out' : 'Delete and sign out',
        cancelLabel: 'Cancel',
        isDestructive: true,
      );
      if (confirmed) await session.signOut();
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not sign out. Try again.')),
      );
    }
  }

  static String _themeName(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'Same as the phone',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  void _showThemeDialog(
    BuildContext context,
    WidgetRef ref,
    ThemeMode current,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Theme'),
        children: [
          RadioGroup<ThemeMode>(
            groupValue: current,
            onChanged: (mode) {
              if (mode != null) {
                ref.read(settingsProvider.notifier).setThemeMode(mode);
                Navigator.pop(context);
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final mode in ThemeMode.values)
                  RadioListTile<ThemeMode>(
                    title: Text(_themeName(mode)),
                    value: mode,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRetentionDialog(
    BuildContext context,
    WidgetRef ref,
    int currentDays,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Data Retention'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Keep field records on device for:'),
            const SizedBox(height: AppSpacing.md),
            RadioGroup<int>(
              groupValue: currentDays,
              onChanged: (val) {
                if (val != null) {
                  ref.read(settingsProvider.notifier).setRetentionDays(val);
                  Navigator.pop(context);
                }
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...[7, 30, 90, 180].map(
                    (days) => RadioListTile<int>(
                      title: Text('$days days'),
                      value: days,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
