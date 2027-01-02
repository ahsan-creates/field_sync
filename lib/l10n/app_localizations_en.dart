// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get signInAgainBanner => 'Sign in again to keep syncing.';

  @override
  String get signIn => 'Sign in';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navHistory => 'History';

  @override
  String get navOutbox => 'Outbox';

  @override
  String get settings => 'Settings';

  @override
  String get newObservation => 'New observation';

  @override
  String get couldNotLoadObservation => 'Could not load this observation.';

  @override
  String get notFound => 'Not found';

  @override
  String get observationGone => 'This observation is no longer on the device.';

  @override
  String get observationTitle => 'Observation';

  @override
  String get edit => 'Edit';

  @override
  String get health => 'Health';

  @override
  String get summaryFieldNotes => 'Summary / Field Notes';

  @override
  String get weather => 'Weather';

  @override
  String get additionalNotes => 'Additional notes';

  @override
  String get closePhoto => 'Close photo';

  @override
  String viewPhoto(int number, int total) {
    return 'View photo $number of $total';
  }

  @override
  String recordId(String id) {
    return 'Record: $id';
  }

  @override
  String createdAt(String date) {
    return 'Created: $date';
  }

  @override
  String get discard => 'Discard';

  @override
  String get retryNow => 'Retry Now';

  @override
  String get historyTitle => 'Research History';

  @override
  String get searchHint => 'Search Observations...';

  @override
  String get noResults => 'No results matched';

  @override
  String get noResultsHint => 'Try adjusting your filters or search keywords.';

  @override
  String get loadingHistory => 'Querying historical research data...';

  @override
  String get couldNotLoadHistory => 'Could not load research archives.';

  @override
  String get filterAll => 'All';

  @override
  String get statusSynced => 'Synced';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusFailed => 'Failed';

  @override
  String get projectLabel => 'PROJECT:';

  @override
  String get outboxTitle => 'Outbox';

  @override
  String get syncNow => 'Sync now';

  @override
  String get outboxEmpty => 'Outbox is empty';

  @override
  String get outboxEmptyHint => 'There is nothing waiting to upload.';

  @override
  String get loadingOutbox => 'Accessing local research outbox...';

  @override
  String get outboxUnavailable => 'Local sync queue unavailable.';

  @override
  String get pendingCaps => 'PENDING';

  @override
  String get failedCaps => 'FAILED';

  @override
  String get retryAll => 'RETRY ALL';

  @override
  String get discardUploadTitle => 'Discard upload?';

  @override
  String get removedFromQueue => 'Removed from the upload queue.';

  @override
  String get couldNotRetry => 'Could not retry. Try again.';

  @override
  String get couldNotUpdateOutbox => 'Could not update the outbox.';

  @override
  String get discardUploadBody =>
      'This record will not be uploaded. The observation stays in History, where you can upload it later.';

  @override
  String get dashboardTitle => 'FieldSync Dashboard';

  @override
  String get notifications => 'Notifications';

  @override
  String get couldNotReachServer => 'Could not reach the server.';

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get loadingStats => 'Loading research stats...';

  @override
  String get couldNotLoadDashboard => 'Could not sync dashboard data.';

  @override
  String get selectProject => 'Select Active Project';

  @override
  String get newEntry => 'New Entry';

  @override
  String get forceSync => 'Force Sync';

  @override
  String get syncFailed => 'Sync failed. Try again.';

  @override
  String get totalObservations => 'Total Observations';

  @override
  String get viewAll => 'View All';

  @override
  String get noProjects =>
      'No projects yet. Ask to be added to one, then pull down to refresh.';

  @override
  String switchedTo(String project) {
    return 'Switched to $project';
  }

  @override
  String get switchNotSaved => 'Switched, but the choice could not be saved.';

  @override
  String get noRecentActivity => 'No recent research activities.';

  @override
  String get recentActivityFailed => 'Failed to load recent activity.';

  @override
  String get activeProject => 'Active Research Project';

  @override
  String get switchProject => 'Switch';

  @override
  String lastUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get allSynced => 'All observations are marked as synced.';

  @override
  String get someUnsynced => 'Some observations are not synced yet.';

  @override
  String get syncHealth => 'Sync Health';

  @override
  String get synchronization => 'Synchronization';

  @override
  String get offlineMode => 'Offline Mode';

  @override
  String get offlineModeHint => 'Force manual synchronization only';

  @override
  String get wifiOnly => 'Sync Over Wi-Fi Only';

  @override
  String get wifiOnlyHint => 'Save cellular data bandwidth';

  @override
  String get dataRetention => 'Data Retention';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get enableNotifications => 'Enable Notifications';

  @override
  String get enableNotificationsHint => 'Sync alerts and project updates';

  @override
  String get appDetails => 'App Details';

  @override
  String get server => 'Server';

  @override
  String get serverNotSet => 'Not set in this build';

  @override
  String get appVersion => 'App Version';

  @override
  String get testCrash => 'Send test crash';

  @override
  String get testCrashReady => 'Closes the app; reopen it to send';

  @override
  String get testCrashOff => 'Crash reporting is not set up in this build';

  @override
  String get licenses => 'Legal & Licenses';

  @override
  String get signOutTitleCase => 'Sign Out';

  @override
  String get signOutQuestion => 'Sign out?';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAndSignOut => 'Delete and sign out';

  @override
  String get cancel => 'Cancel';

  @override
  String get retentionPrompt => 'Keep field records on device for:';

  @override
  String get couldNotSignOut => 'Could not sign out. Try again.';

  @override
  String retentionSummary(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Keep uploaded records for $days days',
      one: 'Keep uploaded records for 1 day',
    );
    return '$_temp0';
  }

  @override
  String dayCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get signOutBody =>
      'This account\'s data will be removed from this phone.';

  @override
  String signOutUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entries have not uploaded. Signing out permanently deletes them.',
      one: '1 entry has not uploaded. Signing out permanently deletes it.',
    );
    return '$_temp0';
  }

  @override
  String get themeSystem => 'Same as the phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get appName => 'FieldSync';

  @override
  String get enterCodePrompt => 'Enter your invite code and choose a password.';

  @override
  String get signInPrompt => 'Sign in to continue.';

  @override
  String get email => 'Email';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get inviteCodeHint => 'XXXX-XXXX-XXXX';

  @override
  String get newPassword => 'New password';

  @override
  String get password => 'Password';

  @override
  String get setPassword => 'Set password';

  @override
  String get havePassword => 'I already have a password';

  @override
  String get haveCode => 'I have an invite code';

  @override
  String get deleteOtherTitle => 'Delete the other account\'s data?';

  @override
  String get deleteAndSignIn => 'Delete and sign in';

  @override
  String minPasswordHint(int count) {
    return 'At least $count characters';
  }

  @override
  String get needEmail => 'Enter your email address.';

  @override
  String get needCode => 'Enter the invite code.';

  @override
  String get needPassword => 'Enter a password.';

  @override
  String get couldNotSignIn => 'Could not sign in on this device. Try again.';

  @override
  String passwordTooShort(int count) {
    return 'Use at least $count characters.';
  }

  @override
  String otherAccountUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entries from another account have not uploaded. Signing in permanently deletes them.',
      one:
          '1 entry from another account has not uploaded. Signing in permanently deletes it.',
    );
    return '$_temp0';
  }

  @override
  String get wrongPassword => 'The email or password is wrong.';

  @override
  String get badInvite => 'The invite code cannot be used. Ask for a new one.';

  @override
  String get tooManyAttempts => 'Too many attempts. Wait a minute.';

  @override
  String get checkInput => 'Check what you entered.';

  @override
  String get unreachable => 'Cannot reach the server. Check your connection.';

  @override
  String get notConfigured => 'This build has no server address.';

  @override
  String get somethingWrong => 'Something went wrong. Try again.';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardObservationTitle => 'Discard observation?';

  @override
  String get keptAsItWas => 'The observation will stay as it was.';

  @override
  String get inputWillBeLost => 'What you entered will be lost.';

  @override
  String draftRestored(String project) {
    return 'Restored your unsaved observation for $project.';
  }

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get couldNotLoadProjects => 'Could not load your projects.';

  @override
  String get noProject => 'No project';

  @override
  String get needProject =>
      'You need a project before recording an observation.';

  @override
  String get loadingProject => 'Loading your project...';

  @override
  String get editObservation => 'Edit Observation';

  @override
  String get captureObservation => 'Capture Observation';

  @override
  String get close => 'Close';

  @override
  String get sectionLocation => 'Location & Timing';

  @override
  String get sectionData => 'Primary Data';

  @override
  String get titleLabel => 'Observation Title';

  @override
  String get titleHint => 'e.g. Unusual Water Sample';

  @override
  String get summaryHint => 'Describe the observation details...';

  @override
  String get sectionMetric => 'Metric Classification';

  @override
  String get sectionMedia => 'Media Attachments';

  @override
  String get specimenHealth => 'Specimen health';

  @override
  String get saveChanges => 'SAVE CHANGES';

  @override
  String get submitLog => 'SUBMIT RESEARCH LOG';

  @override
  String get cameraDenied =>
      'Camera access was not given. Allow it in system settings.';

  @override
  String get galleryDenied =>
      'Photo access was not given. Allow it in system settings.';

  @override
  String get unsupportedPicture => 'This kind of picture cannot be attached.';

  @override
  String get couldNotAddPhoto => 'Could not add the photo.';

  @override
  String get needTitle => 'Error: Observations require at least a title.';

  @override
  String get submitNoPositionTitle => 'Submit without a position?';

  @override
  String get positionNotFoundYet => 'Your position has not been found yet.';

  @override
  String get positionNotRecorded =>
      'No position could be recorded for this observation.';

  @override
  String get submitAnyway => 'Submit anyway';

  @override
  String get goBack => 'Go back';

  @override
  String get couldNotSubmit => 'Could not submit the observation. Try again.';

  @override
  String get changesQueued => 'Changes saved and queued for synchronization.';

  @override
  String get observationQueued => 'Observation queued for synchronization.';

  @override
  String healthPercent(int percent) {
    return '$percent% Health';
  }

  @override
  String percentSpoken(int percent) {
    return '$percent percent';
  }

  @override
  String get healthCritical => 'CRITICAL';

  @override
  String get healthStable => 'STABLE';

  @override
  String get healthPristine => 'PRISTINE';

  @override
  String get satellitePosition => 'SATELLITE POSITION';

  @override
  String get findingPosition => 'Finding your position...';

  @override
  String get tryAgain => 'Try again';

  @override
  String get openSettings => 'Open settings';

  @override
  String get updatePosition => 'Update position';

  @override
  String get locationOff => 'Location is turned off.';

  @override
  String get locationDenied => 'Location permission was not given.';

  @override
  String get locationBlocked =>
      'Location permission is blocked. Allow it in settings.';

  @override
  String get positionFailed =>
      'Could not find your position. Try again in the open.';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get attachedPhoto => 'Attached photo';

  @override
  String get errorTitle => 'Oops! Something went wrong';

  @override
  String get tryAgainTitleCase => 'Try Again';

  @override
  String get noPosition => 'No position recorded';

  @override
  String get keep => 'Keep';

  @override
  String get syncDone => 'Everything is up to date.';

  @override
  String get syncSomeFailed =>
      'Some entries could not be uploaded. See the Outbox.';

  @override
  String get syncOffline => 'No connection. Entries stay in the outbox.';

  @override
  String get syncWaitingForWifi =>
      'Waiting for Wi-Fi. Change this in Settings.';

  @override
  String get syncSignInNeeded => 'Sign in again to sync.';

  @override
  String get syncUnreachable =>
      'Cannot reach the server. It will be tried again.';

  @override
  String get syncTurnedOff => 'Automatic sync is off.';

  @override
  String get errorPhotoMissing => 'A photo file is missing from this phone.';

  @override
  String get errorUnknownProject =>
      'You are no longer a member of this project.';

  @override
  String get errorPhotoTooLarge => 'A photo is too large to upload.';

  @override
  String get errorRejected => 'The server did not accept this entry.';

  @override
  String get statusNotUploaded => 'Not uploaded';

  @override
  String get upload => 'Upload';

  @override
  String get couldNotQueue => 'Could not add it to the outbox. Try again.';

  @override
  String get addedToOutbox => 'Added to the outbox.';

  @override
  String get weatherHint => 'e.g. Light rain, 24 °C';

  @override
  String get notesHint => 'Anything else worth recording';

  @override
  String get notificationsBlocked =>
      'Allow notifications for FieldSync in your phone settings.';

  @override
  String get notificationChannel => 'Sync and projects';

  @override
  String get noticeFailedTitle => 'Upload problem';

  @override
  String noticeFailedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries could not be uploaded. Open the outbox.',
      one: '1 entry could not be uploaded. Open the outbox.',
    );
    return '$_temp0';
  }

  @override
  String get noticeUploadedTitle => 'Upload finished';

  @override
  String noticeUploadedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting entries were uploaded.',
      one: '1 waiting entry was uploaded.',
    );
    return '$_temp0';
  }

  @override
  String get noticeProjectTitle => 'New project';

  @override
  String noticeProjectBody(String names) {
    return 'You were added to $names.';
  }
}
