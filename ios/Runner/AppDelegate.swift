import CoreSpotlight
import FirebaseCore
import Flutter
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    SiriSuggestions.shared.register(messenger: engineBridge.applicationRegistrar.messenger())
  }

  override func application(
    _ application: UIApplication,
    continue userActivity: NSUserActivity,
    restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
  ) -> Bool {
    if SiriSuggestions.shared.open(userActivity) {
      return true
    }
    return super.application(
      application,
      continue: userActivity,
      restorationHandler: restorationHandler
    )
  }
}

// Kept in this source file so the existing Xcode target includes the scene delegate.
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    for userActivity in connectionOptions.userActivities {
      _ = SiriSuggestions.shared.open(userActivity)
    }
  }

  override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    if !SiriSuggestions.shared.open(userActivity) {
      super.scene(scene, continue: userActivity)
    }
  }
}

private class SiriSuggestions {
  static let shared = SiriSuggestions()
  private static let activityType = "jiaqifeng.kanji_dictionary.study-kanji"
  private var channel: FlutterMethodChannel?
  private var configured = false
  private var pendingUserInfo: [AnyHashable: Any]?
  private var activity: NSUserActivity?

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "manji/siri_suggestions", binaryMessenger: messenger)
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      switch call.method {
      case "configure":
        self.configured = true
        result(nil)
        if let userInfo = self.pendingUserInfo {
          self.pendingUserInfo = nil
          channel.invokeMethod("onLaunch", arguments: userInfo)
        }
      case "buildActivity":
        guard let arguments = call.arguments as? [String: Any],
              let title = arguments["title"] as? String else {
          result(FlutterError(code: "invalid-activity", message: "An activity title is required.", details: nil))
          return
        }
        let activity = NSUserActivity(activityType: Self.activityType)
        activity.title = title
        activity.persistentIdentifier = (arguments["userInfo"] as? [String: Any])?["key"] as? String ?? title
        activity.isEligibleForSearch = arguments["isEligibleForSearch"] as? Bool ?? true
        activity.isEligibleForPrediction = arguments["isEligibleForPrediction"] as? Bool ?? true
        activity.userInfo = arguments["userInfo"] as? [String: Any] ?? ["key": title]
        if let keys = arguments["requiredUserInfoKeys"] as? [String] {
          activity.requiredUserInfoKeys = Set(keys)
        }
        activity.suggestedInvocationPhrase = arguments["suggestedInvocationPhrase"] as? String
        if let description = arguments["contentDescription"] as? String {
          let attributes = CSSearchableItemAttributeSet(contentType: .text)
          attributes.contentDescription = description
          activity.contentAttributeSet = attributes
        }
        self.activity?.resignCurrent()
        self.activity = activity
        activity.becomeCurrent()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  @discardableResult
  func open(_ activity: NSUserActivity) -> Bool {
    let userInfo: [AnyHashable: Any]
    if activity.activityType == Self.activityType, let savedUserInfo = activity.userInfo {
      userInfo = savedUserInfo
    } else if activity.activityType.hasPrefix("flutter_siri_suggestions-") {
      // Existing donated shortcuts used the kanji as the activity-type suffix.
      userInfo = ["key": String(activity.activityType.dropFirst("flutter_siri_suggestions-".count))]
    } else {
      return false
    }
    if configured, let channel = channel {
      channel.invokeMethod("onLaunch", arguments: userInfo)
    } else {
      pendingUserInfo = userInfo
    }
    return true
  }
}
