import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/application/app_version_provider.dart';
import 'package:field_sync/shared/application/auth_session_provider.dart';
import 'package:field_sync/shared/application/settings_provider.dart';
import 'package:field_sync/shared/domain/models/app_settings.dart';
import 'package:field_sync/features/settings_auth/presentation/widgets/settings_section.dart';
import 'package:field_sync/features/settings_auth/presentation/widgets/settings_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authSessionProvider);
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: authAsync.when(
        data: (user) => ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            _buildProfileCard(context, ref, user),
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
                    activeThumbColor: AppColors.primary,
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
                    activeThumbColor: AppColors.primary,
                    onChanged: (val) =>
                        ref.read(settingsProvider.notifier).toggleWifiOnly(val),
                  ),
                ),
                SettingsTile(
                  icon: Icons.history_rounded,
                  title: 'Data Retention',
                  subtitle: 'Keep records for ${settings.retentionDays} days',
                  onTap: () => _showRetentionDialog(
                    context,
                    ref,
                    settings.retentionDays,
                  ),
                ),
              ],
            ),

            SettingsSection(
              title: 'Security & Notifications',
              children: [
                SettingsTile(
                  icon: Icons.notifications_active_rounded,
                  title: 'Enable Notifications',
                  subtitle: 'Sync alerts and project updates',
                  trailing: Switch.adaptive(
                    value: settings.enableNotifications,
                    activeThumbColor: AppColors.primary,
                    onChanged: (val) => ref
                        .read(settingsProvider.notifier)
                        .toggleNotifications(val),
                  ),
                ),
                SettingsTile(
                  icon: Icons.fingerprint_rounded,
                  title: 'Biometric Lock',
                  subtitle: 'Unlock with Face ID or fingerprint',
                  trailing: Switch.adaptive(
                    value: settings.biometricLock,
                    activeThumbColor: AppColors.primary,
                    onChanged: (val) => ref
                        .read(settingsProvider.notifier)
                        .toggleBiometricLock(val),
                  ),
                ),
              ],
            ),

            SettingsSection(
              title: 'App Details',
              children: [
                const SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'Environment',
                  trailing: Text(
                    'Mock Mode',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SettingsTile(
                  icon: Icons.code_rounded,
                  title: 'App Version',
                  trailing: Text(ref.watch(appVersionProvider).value ?? ''),
                ),
                SettingsTile(
                  icon: Icons.description_outlined,
                  title: 'Legal & Licenses',
                  onTap: () => showLicensePage(context: context),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),
            _buildSignOutButton(context, ref, user.isAuthenticated),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: AppSpacing.md),
              const Text('Failed to load user profile'),
              TextButton(
                onPressed: () => ref.invalidate(authSessionProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, WidgetRef ref, dynamic user) {
    return Card(
      elevation: 0,
      color: AppColors.primary.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                child: Text(
                  user.name[0],
                  style: const TextStyle(
                    color: AppColors.primary,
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
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: user.isAuthenticated
                          ? AppColors.success.withValues(alpha: 0.1)
                          : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      user.isAuthenticated ? 'VERIFIED' : 'GUEST',
                      style: TextStyle(
                        color: user.isAuthenticated
                            ? AppColors.success
                            : AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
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

  Widget _buildSignOutButton(
    BuildContext context,
    WidgetRef ref,
    bool isAuthenticated,
  ) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              if (isAuthenticated) {
                ref.read(authSessionProvider.notifier).signOut();
              } else {
                ref
                    .read(authSessionProvider.notifier)
                    .signIn('researcher@field-sync.io', 'pass123');
              }
            },
            icon: Icon(
              isAuthenticated ? Icons.logout_rounded : Icons.login_rounded,
            ),
            label: Text(
              isAuthenticated ? 'Sign Out' : 'Sign In as Researcher',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: isAuthenticated
                  ? AppColors.failed
                  : AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        if (isAuthenticated)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Session will be cleared upon logout',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ),
      ],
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
