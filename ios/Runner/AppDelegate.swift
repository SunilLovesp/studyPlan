import FamilyControls
import Flutter
import ManagedSettings
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    PhoneLock.shared.clearIfExpired()
    NotificationCenter.default.addObserver(
      forName: UIApplication.didBecomeActiveNotification,
      object: nil,
      queue: .main
    ) { _ in
      PhoneLock.shared.clearIfExpired()
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "StudyflowPhoneLock") {
      PhoneLock.shared.register(messenger: registrar.messenger())
    }
  }
}

/// Blocks every other app (and websites) with the Screen Time API while a
/// locked focus session is running. Apple exempts the calling app from
/// `.all()`, so Studyflow itself stays usable to show the countdown.
///
/// The shield lives in the system, not in this process: it stays on if
/// Studyflow is closed, and is removed the next time Studyflow becomes active
/// after the session's end time.
///
/// Requires the `com.apple.developer.family-controls` entitlement, which is
/// only available to paid Apple Developer Program teams.
final class PhoneLock {
  static let shared = PhoneLock()

  private let store = ManagedSettingsStore()
  private let startedAtKey = "studyflow.phoneLock.startedAt"
  private let endsAtKey = "studyflow.phoneLock.endsAt"
  private let reminderId = "studyflow.phoneLock.finished"

  private enum LockError: LocalizedError {
    case unsupportedOS
    var errorDescription: String? { "Blocking other apps needs iOS 16 or later." }
  }

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "studyflow/phone_lock", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return }
      switch call.method {
      case "prepare":
        Task { @MainActor in
          do {
            try await self.authorize()
            result(nil)
          } catch {
            result(self.flutterError(error))
          }
        }
      case "start":
        guard
          let args = call.arguments as? [String: Any],
          let startedAtMs = args["startedAtMs"] as? NSNumber,
          let endsAtMs = args["endsAtMs"] as? NSNumber
        else {
          result(FlutterError(code: "bad_args", message: "Missing session times.", details: nil))
          return
        }
        Task { @MainActor in
          do {
            try await self.authorize()
            self.engage(
              startedAt: Date(timeIntervalSince1970: startedAtMs.doubleValue / 1000),
              endsAt: Date(timeIntervalSince1970: endsAtMs.doubleValue / 1000)
            )
            result(true)
          } catch {
            result(self.flutterError(error))
          }
        }
      case "stop":
        self.release()
        result(nil)
      case "isLocked":
        result(self.isShielding)
      case "activeSession":
        guard let endsAt = self.storedDate(self.endsAtKey), endsAt > Date(),
          let startedAt = self.storedDate(self.startedAtKey)
        else {
          result(nil)
          return
        }
        result([
          "startedAtMs": Int64(startedAt.timeIntervalSince1970 * 1000),
          "endsAtMs": Int64(endsAt.timeIntervalSince1970 * 1000),
        ])
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Removes the shield once the stored end time has passed.
  func clearIfExpired() {
    if let endsAt = storedDate(endsAtKey), endsAt <= Date() {
      release()
    }
  }

  private var isShielding: Bool { store.shield.applicationCategories != nil }

  @MainActor
  private func authorize() async throws {
    guard #available(iOS 16.0, *) else { throw LockError.unsupportedOS }
    if AuthorizationCenter.shared.authorizationStatus != .approved {
      try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
    }
    // Used to tell the user when the session ends while Studyflow is closed.
    _ = try? await UNUserNotificationCenter.current()
      .requestAuthorization(options: [.alert, .sound])
  }

  private func engage(startedAt: Date, endsAt: Date) {
    UIApplication.shared.isIdleTimerDisabled = true
    store.shield.applicationCategories = .all()
    store.shield.webDomainCategories = .all()
    UserDefaults.standard.set(startedAt.timeIntervalSince1970, forKey: startedAtKey)
    UserDefaults.standard.set(endsAt.timeIntervalSince1970, forKey: endsAtKey)
    scheduleFinishedReminder(at: endsAt)
  }

  private func release() {
    UIApplication.shared.isIdleTimerDisabled = false
    if #available(iOS 16.0, *) {
      store.clearAllSettings()
    } else {
      store.shield.applicationCategories = nil
      store.shield.webDomainCategories = nil
    }
    UserDefaults.standard.removeObject(forKey: startedAtKey)
    UserDefaults.standard.removeObject(forKey: endsAtKey)
    UNUserNotificationCenter.current()
      .removePendingNotificationRequests(withIdentifiers: [reminderId])
  }

  private func scheduleFinishedReminder(at endsAt: Date) {
    let content = UNMutableNotificationContent()
    content.title = "Focus session complete"
    content.body = "Open Studyflow to unlock your apps."
    content.sound = .default
    let trigger = UNTimeIntervalNotificationTrigger(
      timeInterval: max(1, endsAt.timeIntervalSinceNow),
      repeats: false
    )
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [reminderId])
    center.add(UNNotificationRequest(identifier: reminderId, content: content, trigger: trigger))
  }

  private func storedDate(_ key: String) -> Date? {
    let seconds = UserDefaults.standard.double(forKey: key)
    return seconds > 0 ? Date(timeIntervalSince1970: seconds) : nil
  }

  private func flutterError(_ error: Error) -> FlutterError {
    FlutterError(
      code: "screen_time_unavailable",
      message: error.localizedDescription,
      details: nil
    )
  }
}
