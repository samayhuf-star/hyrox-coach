import UIKit
#if canImport(OneSignalFramework)
import OneSignalFramework
#endif

/// Starts OneSignal when an App ID is configured. Missing and `PENDING` IDs do nothing.
enum PushNotifications {
    static func start(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        let environment = ProcessInfo.processInfo.environment[PushAppConfig.environmentKey]
        let configured = Bundle.main.object(forInfoDictionaryKey: PushAppConfig.infoPlistKey) as? String
        guard let appID = PushAppConfig.resolvedAppID(environmentValue: environment, configuredValue: configured) else { return }
        #if canImport(OneSignalFramework)
        OneSignal.initialize(appID, withLaunchOptions: launchOptions)
        #else
        _ = appID
        #endif
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        PushNotifications.start(launchOptions: launchOptions)
        return true
    }
}
