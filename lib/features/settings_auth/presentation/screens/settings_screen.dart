import 'package:field_sync/shared/widgets/glass/glass_dialog.dart';
import 'package:field_sync/core/theme/app_radius.dart';
import 'package:field_sync/shared/widgets/app_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/shared/application/crash_providers.dart';
import 'package:field_sync/core/config/api_config.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/application/app_version_provider.dart';
import 'package:field_sync/shared/application/auth_session_provider.dart';
import 'package:field_sync/shared/application/notices_provider.dart';
import 'package:field_sync/shared/application/settings_provider.dart';
import 'package:field_sync/shared/domain/models/user_session.dart';
import 'package:field_sync/shared/widgets/confirm_dialog.dart';
import 'package:field_sync/shared/domain/models/app_settings.dart';
import 'package:field_sync/features/settings_auth/presentation/widgets/settings_section.dart';
import 'package:field_sync/features/settings_auth/presentation/widgets/settings_tile.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider).value;
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();

    return AppScaffold(
      appBar: AppBar(title: Text(context.l10n.settings)),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                MediaQuery.paddingOf(context).bottom + AppSpacing.xl,
              ),
              children: [
                _buildProfileCard(context, user),
                const SizedBox(height: AppSpacing.lg),

                SettingsSection(
                  title: context.l10n.synchronization,
                  children: [
                    SettingsTile(
                      icon: Icons.wifi_off_rounded,
                      title: context.l10n.offlineMode,
                      subtitle: context.l10n.offlineModeHint,
                      trailing: Switch.adaptive(
                        value: settings.isOfflineMode,
                        onChanged: (val) => ref
                            .read(settingsProvider.notifier)
                            .toggleOfflineMode(val),
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.wifi_rounded,
                      title: context.l10n.wifiOnly,
                      subtitle: context.l10n.wifiOnlyHint,
                      trailing: Switch.adaptive(
                        value: settings.syncOverWifiOnly,
                        onChanged: (val) => ref
                            .read(settingsProvider.notifier)
                            .toggleWifiOnly(val),
                      ),
                    ),
                    SettingsTile(
                      icon: Icons.history_rounded,
                      title: context.l10n.dataRetention,
                      subtitle: context.l10n.retentionSummary(
                        settings.retentionDays,
                      ),
                      onTap: () => _showRetentionDialog(
                        context,
                        ref,
                        settings.retentionDays,
                      ),
                    ),
                  ],
                ),

                SettingsSection(
                  title: context.l10n.appearance,
                  children: [
                    SettingsTile(
                      icon: Icons.dark_mode_outlined,
                      title: context.l10n.theme,
                      subtitle: _themeName(context.l10n, settings.themeMode),
                      onTap: () =>
                          _showThemeDialog(context, ref, settings.themeMode),
                    ),
                  ],
                ),

                SettingsSection(
                  title: context.l10n.notifications,
                  children: [
                    SettingsTile(
                      icon: Icons.notifications_active_rounded,
                      title: context.l10n.enableNotifications,
                      subtitle: context.l10n.enableNotificationsHint,
                      trailing: Switch.adaptive(
                        value: settings.enableNotifications,
                        onChanged: (val) =>
                            _toggleNotifications(context, ref, val),
                      ),
                    ),
                  ],
                ),

                SettingsSection(
                  title: context.l10n.appDetails,
                  children: [
                    SettingsTile(
                      icon: Icons.dns_outlined,
                      title: context.l10n.server,
                      subtitle: ApiConfig.baseUrl.isEmpty
                          ? context.l10n.serverNotSet
                          : ApiConfig.baseUrl,
                    ),
                    SettingsTile(
                      icon: Icons.code_rounded,
                      title: context.l10n.appVersion,
                      trailing: Text(ref.watch(appVersionProvider).value ?? ''),
                    ),
                    // Only in builds made to check crash reporting.
                    if (const bool.fromEnvironment('CRASH_TEST'))
                      SettingsTile(
                        icon: Icons.bug_report_outlined,
                        title: context.l10n.testCrash,
                        subtitle: ref.watch(crashReporterProvider).isEnabled
                            ? context.l10n.testCrashReady
                            : context.l10n.testCrashOff,
                        onTap: () => ref.read(crashReporterProvider).crash(),
                      ),
                    SettingsTile(
                      icon: Icons.description_outlined,
                      title: context.l10n.licenses,
                      onTap: () => showLicensePage(context: context),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xl),
                _buildSignOutButton(context, ref),
              ],
            ),
    );
  }

  Future<void> _toggleNotifications(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final notifier = ref.read(notifierProvider);
    await ref.read(settingsProvider.notifier).toggleNotifications(value);
    if (value && !await notifier.requestPermission()) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.notificationsBlocked)),
      );
    }
  }

  Widget _buildProfileCard(BuildContext context, UserSession user) {
    return Card(
      elevation: 0,
      color: context.colors.primary.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.md,
        side: BorderSide(color: context.colors.primary.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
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
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.titleLarge,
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
      // Outlined: signing out is not what the screen is mainly for.
      child: OutlinedButton.icon(
        onPressed: () => _signOut(context, ref),
        icon: const Icon(Icons.logout_rounded),
        label: Text(context.l10n.signOutTitleCase),
        style: OutlinedButton.styleFrom(
          foregroundColor: context.colors.failed,
          side: BorderSide(color: context.colors.failed),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final session = ref.read(authSessionProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final unsent = await session.unsentCount();
      if (!context.mounted) return;
      final confirmed = await confirmAction(
        context,
        title: l10n.signOutQuestion,
        message: unsent == 0 ? l10n.signOutBody : l10n.signOutUnsent(unsent),
        confirmLabel: unsent == 0 ? l10n.signOut : l10n.deleteAndSignOut,
        cancelLabel: l10n.cancel,
        isDestructive: true,
      );
      if (confirmed) await session.signOut();
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotSignOut)));
    }
  }

  static String _themeName(AppLocalizations l10n, ThemeMode mode) =>
      switch (mode) {
        ThemeMode.system => l10n.themeSystem,
        ThemeMode.light => l10n.themeLight,
        ThemeMode.dark => l10n.themeDark,
      };

  void _showThemeDialog(
    BuildContext context,
    WidgetRef ref,
    ThemeMode current,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => GlassDialog(
        title: context.l10n.theme,
        content: RadioGroup<ThemeMode>(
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
                  contentPadding: EdgeInsets.zero,
                  title: Text(_themeName(context.l10n, mode)),
                  value: mode,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRetentionDialog(
    BuildContext context,
    WidgetRef ref,
    int currentDays,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => GlassDialog(
        title: context.l10n.dataRetention,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.retentionPrompt),
            const SizedBox(height: AppSpacing.lg),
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
                  for (final days in [7, 30, 90, 180])
                    RadioListTile<int>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.dayCount(days)),
                      value: days,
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
