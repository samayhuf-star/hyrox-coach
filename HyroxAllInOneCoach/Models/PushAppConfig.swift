import Foundation

/// Resolves the OneSignal App ID. A missing value, a blank value, or `PENDING` means push stays off.
enum PushAppConfig {
    static let environmentKey = "EXPO_PUBLIC_ONESIGNAL_APP_ID"
    static let infoPlistKey = "OneSignalAppID"
    static let pendingSentinel = "PENDING"

    static func resolvedAppID(environmentValue: String?, configuredValue: String?) -> String? {
        if let environmentValue {
            let trimmed = environmentValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { return usable(trimmed) }
        }
        if let configuredValue {
            let trimmed = configuredValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { return usable(trimmed) }
        }
        return nil
    }

    private static func usable(_ value: String) -> String? {
        if value.caseInsensitiveCompare(pendingSentinel) == .orderedSame { return nil }
        if value.hasPrefix("$(") { return nil }
        return value
    }
}
