import 'package:field_sync/l10n/l10n.dart';
import 'package:field_sync/shared/application/repository_providers.dart';
import 'package:field_sync/shared/data/repositories/settings_repository.dart';
import 'package:field_sync/shared/data/services/notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_provider.g.dart';

@Riverpod(keepAlive: true)
Notifier notifier(Ref ref) => DeviceNotifier();

@Riverpod(keepAlive: true)
Notices notices(Ref ref) =>
    Notices(ref.watch(notifierProvider), ref.watch(settingsRepositoryProvider));

/// What the researcher is told while not looking, if they want to be.
class Notices {
  Notices(this._notifier, this._settings);

  final Notifier _notifier;
  final SettingsRepository _settings;

  /// There is no screen to take the language from.
  AppLocalizations get _l10n =>
      lookupAppLocalizations(AppLocalizations.supportedLocales.first);

  Future<void> askPermission() async {
    if (await _wanted()) await _notifier.requestPermission();
  }

  Future<void> uploadsFailed(int count) => _show(
    NoticeKind.uploadFailed,
    _l10n.noticeFailedTitle,
    _l10n.noticeFailedBody(count),
  );

  /// Entries that had to wait have now been sent.
  Future<void> uploaded(int count) => _show(
    NoticeKind.uploaded,
    _l10n.noticeUploadedTitle,
    _l10n.noticeUploadedBody(count),
  );

  Future<void> addedToProjects(List<String> names) => _show(
    NoticeKind.newProject,
    _l10n.noticeProjectTitle,
    _l10n.noticeProjectBody(names.join(', ')),
  );

  Future<bool> _wanted() async =>
      (await _settings.getSettings()).enableNotifications;

  Future<void> _show(NoticeKind kind, String title, String body) async {
    if (!await _wanted()) return;
    await _notifier.show(
      kind,
      channel: _l10n.notificationChannel,
      title: title,
      body: body,
    );
  }
}
