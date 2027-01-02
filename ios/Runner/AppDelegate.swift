import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    excludeDataFromBackup()
    // Lets notifications show while the app is open.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}

/// Keeps the database and photos, which hold positions, out of iCloud and
/// computer backups. Android does the same in its manifest.
///
/// The folder and what is in it are both marked. Call it again after files may
/// have been created.
func excludeDataFromBackup() {
  let files = FileManager.default
  guard let documents = files.urls(for: .documentDirectory, in: .userDomainMask).first
  else { return }

  let contents =
    (try? files.contentsOfDirectory(at: documents, includingPropertiesForKeys: nil)) ?? []
  var values = URLResourceValues()
  values.isExcludedFromBackup = true
  for var url in [documents] + contents {
    do {
      try url.setResourceValues(values)
    } catch {
      NSLog("Not excluded from backup: %@", error.localizedDescription)
    }
  }
}
