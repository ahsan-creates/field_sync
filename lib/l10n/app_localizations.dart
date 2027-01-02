import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @signInAgainBanner.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to keep syncing.'**
  String get signInAgainBanner;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navOutbox.
  ///
  /// In en, this message translates to:
  /// **'Outbox'**
  String get navOutbox;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @newObservation.
  ///
  /// In en, this message translates to:
  /// **'New observation'**
  String get newObservation;

  /// No description provided for @couldNotLoadObservation.
  ///
  /// In en, this message translates to:
  /// **'Could not load this observation.'**
  String get couldNotLoadObservation;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @observationGone.
  ///
  /// In en, this message translates to:
  /// **'This observation is no longer on the device.'**
  String get observationGone;

  /// No description provided for @observationTitle.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get observationTitle;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @summaryFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Summary / Field Notes'**
  String get summaryFieldNotes;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// No description provided for @additionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional notes'**
  String get additionalNotes;

  /// No description provided for @closePhoto.
  ///
  /// In en, this message translates to:
  /// **'Close photo'**
  String get closePhoto;

  /// No description provided for @viewPhoto.
  ///
  /// In en, this message translates to:
  /// **'View photo {number} of {total}'**
  String viewPhoto(int number, int total);

  /// No description provided for @recordId.
  ///
  /// In en, this message translates to:
  /// **'Record: {id}'**
  String recordId(String id);

  /// No description provided for @createdAt.
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String createdAt(String date);

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @retryNow.
  ///
  /// In en, this message translates to:
  /// **'Retry Now'**
  String get retryNow;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Research History'**
  String get historyTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Observations...'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results matched'**
  String get noResults;

  /// No description provided for @noResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your filters or search keywords.'**
  String get noResultsHint;

  /// No description provided for @loadingHistory.
  ///
  /// In en, this message translates to:
  /// **'Querying historical research data...'**
  String get loadingHistory;

  /// No description provided for @couldNotLoadHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load research archives.'**
  String get couldNotLoadHistory;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @statusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get statusSynced;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @projectLabel.
  ///
  /// In en, this message translates to:
  /// **'PROJECT:'**
  String get projectLabel;

  /// No description provided for @outboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Outbox'**
  String get outboxTitle;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @outboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'Outbox is empty'**
  String get outboxEmpty;

  /// No description provided for @outboxEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'There is nothing waiting to upload.'**
  String get outboxEmptyHint;

  /// No description provided for @loadingOutbox.
  ///
  /// In en, this message translates to:
  /// **'Accessing local research outbox...'**
  String get loadingOutbox;

  /// No description provided for @outboxUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Local sync queue unavailable.'**
  String get outboxUnavailable;

  /// No description provided for @pendingCaps.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get pendingCaps;

  /// No description provided for @failedCaps.
  ///
  /// In en, this message translates to:
  /// **'FAILED'**
  String get failedCaps;

  /// No description provided for @retryAll.
  ///
  /// In en, this message translates to:
  /// **'RETRY ALL'**
  String get retryAll;

  /// No description provided for @discardUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard upload?'**
  String get discardUploadTitle;

  /// No description provided for @removedFromQueue.
  ///
  /// In en, this message translates to:
  /// **'Removed from the upload queue.'**
  String get removedFromQueue;

  /// No description provided for @couldNotRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not retry. Try again.'**
  String get couldNotRetry;

  /// No description provided for @couldNotUpdateOutbox.
  ///
  /// In en, this message translates to:
  /// **'Could not update the outbox.'**
  String get couldNotUpdateOutbox;

  /// No description provided for @discardUploadBody.
  ///
  /// In en, this message translates to:
  /// **'This record will not be uploaded. The observation stays in History, where you can upload it later.'**
  String get discardUploadBody;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'FieldSync Dashboard'**
  String get dashboardTitle;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @couldNotReachServer.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server.'**
  String get couldNotReachServer;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @loadingStats.
  ///
  /// In en, this message translates to:
  /// **'Loading research stats...'**
  String get loadingStats;

  /// No description provided for @couldNotLoadDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not sync dashboard data.'**
  String get couldNotLoadDashboard;

  /// No description provided for @selectProject.
  ///
  /// In en, this message translates to:
  /// **'Select Active Project'**
  String get selectProject;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New Entry'**
  String get newEntry;

  /// No description provided for @forceSync.
  ///
  /// In en, this message translates to:
  /// **'Force Sync'**
  String get forceSync;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed. Try again.'**
  String get syncFailed;

  /// No description provided for @totalObservations.
  ///
  /// In en, this message translates to:
  /// **'Total Observations'**
  String get totalObservations;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects yet. Ask to be added to one, then pull down to refresh.'**
  String get noProjects;

  /// No description provided for @switchedTo.
  ///
  /// In en, this message translates to:
  /// **'Switched to {project}'**
  String switchedTo(String project);

  /// No description provided for @switchNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Switched, but the choice could not be saved.'**
  String get switchNotSaved;

  /// No description provided for @noRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'No recent research activities.'**
  String get noRecentActivity;

  /// No description provided for @recentActivityFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load recent activity.'**
  String get recentActivityFailed;

  /// No description provided for @activeProject.
  ///
  /// In en, this message translates to:
  /// **'Active Research Project'**
  String get activeProject;

  /// No description provided for @switchProject.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchProject;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String lastUpdated(String date);

  /// No description provided for @allSynced.
  ///
  /// In en, this message translates to:
  /// **'All observations are marked as synced.'**
  String get allSynced;

  /// No description provided for @someUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Some observations are not synced yet.'**
  String get someUnsynced;

  /// No description provided for @syncHealth.
  ///
  /// In en, this message translates to:
  /// **'Sync Health'**
  String get syncHealth;

  /// No description provided for @synchronization.
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get synchronization;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get offlineMode;

  /// No description provided for @offlineModeHint.
  ///
  /// In en, this message translates to:
  /// **'Force manual synchronization only'**
  String get offlineModeHint;

  /// No description provided for @wifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Sync Over Wi-Fi Only'**
  String get wifiOnly;

  /// No description provided for @wifiOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Save cellular data bandwidth'**
  String get wifiOnlyHint;

  /// No description provided for @dataRetention.
  ///
  /// In en, this message translates to:
  /// **'Data Retention'**
  String get dataRetention;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @enableNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Sync alerts and project updates'**
  String get enableNotificationsHint;

  /// No description provided for @appDetails.
  ///
  /// In en, this message translates to:
  /// **'App Details'**
  String get appDetails;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get server;

  /// No description provided for @serverNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set in this build'**
  String get serverNotSet;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @testCrash.
  ///
  /// In en, this message translates to:
  /// **'Send test crash'**
  String get testCrash;

  /// No description provided for @testCrashReady.
  ///
  /// In en, this message translates to:
  /// **'Closes the app; reopen it to send'**
  String get testCrashReady;

  /// No description provided for @testCrashOff.
  ///
  /// In en, this message translates to:
  /// **'Crash reporting is not set up in this build'**
  String get testCrashOff;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Legal & Licenses'**
  String get licenses;

  /// No description provided for @signOutTitleCase.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutTitleCase;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQuestion;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAndSignOut.
  ///
  /// In en, this message translates to:
  /// **'Delete and sign out'**
  String get deleteAndSignOut;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retentionPrompt.
  ///
  /// In en, this message translates to:
  /// **'Keep field records on device for:'**
  String get retentionPrompt;

  /// No description provided for @couldNotSignOut.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out. Try again.'**
  String get couldNotSignOut;

  /// No description provided for @retentionSummary.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Keep uploaded records for 1 day} other{Keep uploaded records for {days} days}}'**
  String retentionSummary(int days);

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String dayCount(int days);

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'This account\'s data will be removed from this phone.'**
  String get signOutBody;

  /// No description provided for @signOutUnsent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry has not uploaded. Signing out permanently deletes it.} other{{count} entries have not uploaded. Signing out permanently deletes them.}}'**
  String signOutUnsent(int count);

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'FieldSync'**
  String get appName;

  /// No description provided for @enterCodePrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your invite code and choose a password.'**
  String get enterCodePrompt;

  /// No description provided for @signInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue.'**
  String get signInPrompt;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @inviteCodeHint.
  ///
  /// In en, this message translates to:
  /// **'XXXX-XXXX-XXXX'**
  String get inviteCodeHint;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get setPassword;

  /// No description provided for @havePassword.
  ///
  /// In en, this message translates to:
  /// **'I already have a password'**
  String get havePassword;

  /// No description provided for @haveCode.
  ///
  /// In en, this message translates to:
  /// **'I have an invite code'**
  String get haveCode;

  /// No description provided for @deleteOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the other account\'s data?'**
  String get deleteOtherTitle;

  /// No description provided for @deleteAndSignIn.
  ///
  /// In en, this message translates to:
  /// **'Delete and sign in'**
  String get deleteAndSignIn;

  /// No description provided for @minPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String minPasswordHint(int count);

  /// No description provided for @needEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get needEmail;

  /// No description provided for @needCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the invite code.'**
  String get needCode;

  /// No description provided for @needPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter a password.'**
  String get needPassword;

  /// No description provided for @couldNotSignIn.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in on this device. Try again.'**
  String get couldNotSignIn;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters.'**
  String passwordTooShort(int count);

  /// No description provided for @otherAccountUnsent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry from another account has not uploaded. Signing in permanently deletes it.} other{{count} entries from another account have not uploaded. Signing in permanently deletes them.}}'**
  String otherAccountUnsent(int count);

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The email or password is wrong.'**
  String get wrongPassword;

  /// No description provided for @badInvite.
  ///
  /// In en, this message translates to:
  /// **'The invite code cannot be used. Ask for a new one.'**
  String get badInvite;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute.'**
  String get tooManyAttempts;

  /// No description provided for @checkInput.
  ///
  /// In en, this message translates to:
  /// **'Check what you entered.'**
  String get checkInput;

  /// No description provided for @unreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection.'**
  String get unreachable;

  /// No description provided for @notConfigured.
  ///
  /// In en, this message translates to:
  /// **'This build has no server address.'**
  String get notConfigured;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get somethingWrong;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardObservationTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard observation?'**
  String get discardObservationTitle;

  /// No description provided for @keptAsItWas.
  ///
  /// In en, this message translates to:
  /// **'The observation will stay as it was.'**
  String get keptAsItWas;

  /// No description provided for @inputWillBeLost.
  ///
  /// In en, this message translates to:
  /// **'What you entered will be lost.'**
  String get inputWillBeLost;

  /// No description provided for @draftRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored your unsaved observation for {project}.'**
  String draftRestored(String project);

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @couldNotLoadProjects.
  ///
  /// In en, this message translates to:
  /// **'Could not load your projects.'**
  String get couldNotLoadProjects;

  /// No description provided for @noProject.
  ///
  /// In en, this message translates to:
  /// **'No project'**
  String get noProject;

  /// No description provided for @needProject.
  ///
  /// In en, this message translates to:
  /// **'You need a project before recording an observation.'**
  String get needProject;

  /// No description provided for @loadingProject.
  ///
  /// In en, this message translates to:
  /// **'Loading your project...'**
  String get loadingProject;

  /// No description provided for @editObservation.
  ///
  /// In en, this message translates to:
  /// **'Edit Observation'**
  String get editObservation;

  /// No description provided for @captureObservation.
  ///
  /// In en, this message translates to:
  /// **'Capture Observation'**
  String get captureObservation;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @sectionLocation.
  ///
  /// In en, this message translates to:
  /// **'Location & Timing'**
  String get sectionLocation;

  /// No description provided for @sectionData.
  ///
  /// In en, this message translates to:
  /// **'Primary Data'**
  String get sectionData;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Observation Title'**
  String get titleLabel;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Unusual Water Sample'**
  String get titleHint;

  /// No description provided for @summaryHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the observation details...'**
  String get summaryHint;

  /// No description provided for @sectionMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric Classification'**
  String get sectionMetric;

  /// No description provided for @sectionMedia.
  ///
  /// In en, this message translates to:
  /// **'Media Attachments'**
  String get sectionMedia;

  /// No description provided for @specimenHealth.
  ///
  /// In en, this message translates to:
  /// **'Specimen health'**
  String get specimenHealth;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'SAVE CHANGES'**
  String get saveChanges;

  /// No description provided for @submitLog.
  ///
  /// In en, this message translates to:
  /// **'SUBMIT RESEARCH LOG'**
  String get submitLog;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access was not given. Allow it in system settings.'**
  String get cameraDenied;

  /// No description provided for @galleryDenied.
  ///
  /// In en, this message translates to:
  /// **'Photo access was not given. Allow it in system settings.'**
  String get galleryDenied;

  /// No description provided for @unsupportedPicture.
  ///
  /// In en, this message translates to:
  /// **'This kind of picture cannot be attached.'**
  String get unsupportedPicture;

  /// No description provided for @couldNotAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not add the photo.'**
  String get couldNotAddPhoto;

  /// No description provided for @needTitle.
  ///
  /// In en, this message translates to:
  /// **'Error: Observations require at least a title.'**
  String get needTitle;

  /// No description provided for @submitNoPositionTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit without a position?'**
  String get submitNoPositionTitle;

  /// No description provided for @positionNotFoundYet.
  ///
  /// In en, this message translates to:
  /// **'Your position has not been found yet.'**
  String get positionNotFoundYet;

  /// No description provided for @positionNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'No position could be recorded for this observation.'**
  String get positionNotRecorded;

  /// No description provided for @submitAnyway.
  ///
  /// In en, this message translates to:
  /// **'Submit anyway'**
  String get submitAnyway;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @couldNotSubmit.
  ///
  /// In en, this message translates to:
  /// **'Could not submit the observation. Try again.'**
  String get couldNotSubmit;

  /// No description provided for @changesQueued.
  ///
  /// In en, this message translates to:
  /// **'Changes saved and queued for synchronization.'**
  String get changesQueued;

  /// No description provided for @observationQueued.
  ///
  /// In en, this message translates to:
  /// **'Observation queued for synchronization.'**
  String get observationQueued;

  /// No description provided for @healthPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Health'**
  String healthPercent(int percent);

  /// No description provided for @percentSpoken.
  ///
  /// In en, this message translates to:
  /// **'{percent} percent'**
  String percentSpoken(int percent);

  /// No description provided for @healthCritical.
  ///
  /// In en, this message translates to:
  /// **'CRITICAL'**
  String get healthCritical;

  /// No description provided for @healthStable.
  ///
  /// In en, this message translates to:
  /// **'STABLE'**
  String get healthStable;

  /// No description provided for @healthPristine.
  ///
  /// In en, this message translates to:
  /// **'PRISTINE'**
  String get healthPristine;

  /// No description provided for @satellitePosition.
  ///
  /// In en, this message translates to:
  /// **'SATELLITE POSITION'**
  String get satellitePosition;

  /// No description provided for @findingPosition.
  ///
  /// In en, this message translates to:
  /// **'Finding your position...'**
  String get findingPosition;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @updatePosition.
  ///
  /// In en, this message translates to:
  /// **'Update position'**
  String get updatePosition;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off.'**
  String get locationOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not given.'**
  String get locationDenied;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked. Allow it in settings.'**
  String get locationBlocked;

  /// No description provided for @positionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not find your position. Try again in the open.'**
  String get positionFailed;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @attachedPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attached photo'**
  String get attachedPhoto;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Oops! Something went wrong'**
  String get errorTitle;

  /// No description provided for @tryAgainTitleCase.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgainTitleCase;

  /// No description provided for @noPosition.
  ///
  /// In en, this message translates to:
  /// **'No position recorded'**
  String get noPosition;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @syncDone.
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date.'**
  String get syncDone;

  /// No description provided for @syncSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'Some entries could not be uploaded. See the Outbox.'**
  String get syncSomeFailed;

  /// No description provided for @syncOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Entries stay in the outbox.'**
  String get syncOffline;

  /// No description provided for @syncWaitingForWifi.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi. Change this in Settings.'**
  String get syncWaitingForWifi;

  /// No description provided for @syncSignInNeeded.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to sync.'**
  String get syncSignInNeeded;

  /// No description provided for @syncUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. It will be tried again.'**
  String get syncUnreachable;

  /// No description provided for @syncTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Automatic sync is off.'**
  String get syncTurnedOff;

  /// No description provided for @errorPhotoMissing.
  ///
  /// In en, this message translates to:
  /// **'A photo file is missing from this phone.'**
  String get errorPhotoMissing;

  /// No description provided for @errorUnknownProject.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a member of this project.'**
  String get errorUnknownProject;

  /// No description provided for @errorPhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'A photo is too large to upload.'**
  String get errorPhotoTooLarge;

  /// No description provided for @errorRejected.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept this entry.'**
  String get errorRejected;

  /// No description provided for @statusNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'Not uploaded'**
  String get statusNotUploaded;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @couldNotQueue.
  ///
  /// In en, this message translates to:
  /// **'Could not add it to the outbox. Try again.'**
  String get couldNotQueue;

  /// No description provided for @addedToOutbox.
  ///
  /// In en, this message translates to:
  /// **'Added to the outbox.'**
  String get addedToOutbox;

  /// No description provided for @weatherHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Light rain, 24 °C'**
  String get weatherHint;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else worth recording'**
  String get notesHint;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for FieldSync in your phone settings.'**
  String get notificationsBlocked;

  /// No description provided for @notificationChannel.
  ///
  /// In en, this message translates to:
  /// **'Sync and projects'**
  String get notificationChannel;

  /// No description provided for @noticeFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload problem'**
  String get noticeFailedTitle;

  /// No description provided for @noticeFailedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry could not be uploaded. Open the outbox.} other{{count} entries could not be uploaded. Open the outbox.}}'**
  String noticeFailedBody(int count);

  /// No description provided for @noticeUploadedTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload finished'**
  String get noticeUploadedTitle;

  /// No description provided for @noticeUploadedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 waiting entry was uploaded.} other{{count} waiting entries were uploaded.}}'**
  String noticeUploadedBody(int count);

  /// No description provided for @noticeProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get noticeProjectTitle;

  /// No description provided for @noticeProjectBody.
  ///
  /// In en, this message translates to:
  /// **'You were added to {names}.'**
  String noticeProjectBody(String names);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
