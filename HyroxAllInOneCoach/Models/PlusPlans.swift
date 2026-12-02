import Foundation

/// Hybrid Plus plans and the copy shown when the App Store price is not loaded yet.
/// Weekly, Monthly, and Yearly include a 7-day free trial. Lifetime is a one-time purchase.
enum PlusPlanKind: String, CaseIterable, Identifiable {
    case weekly, monthly, yearly, lifetime

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weekly: "Weekly"
        case .monthly: "Monthly"
        case .yearly: "Yearly"
        case .lifetime: "Lifetime"
        }
    }

    /// Subscription length required next to the price on the paywall.
    var lengthLabel: String {
        switch self {
        case .weekly: "1 week"
        case .monthly: "1 month"
        case .yearly: "1 year"
        case .lifetime: "Lifetime"
        }
    }

    var includesFreeTrial: Bool { self != .lifetime }

    /// Standard display price, including the billing period. Used only when RevenueCat has no localized price.
    var fallbackPriceLine: String {
        switch self {
        case .weekly: "$2.99/week"
        case .monthly: "$5.99/month"
        case .yearly: "$29.99/year"
        case .lifetime: "$39.99 one-time"
        }
    }

    /// App Store product identifiers for the Hybrid Plus offering.
    var storeProductIDs: [String] {
        switch self {
        case .weekly: ["hybrid_plus_weekly"]
        case .monthly: ["hybrid_plus_monthly"]
        case .yearly: ["hybrid_plus_yearly", "hybrid_plus_annual"]
        case .lifetime: ["hybrid_plus_lifetime"]
        }
    }

    /// RevenueCat package identifiers, including the standard `$rc_` packages.
    var packageIdentifiers: [String] {
        switch self {
        case .weekly: ["$rc_weekly", "weekly"]
        case .monthly: ["$rc_monthly", "monthly"]
        case .yearly: ["$rc_annual", "annual", "yearly"]
        case .lifetime: ["$rc_lifetime", "lifetime"]
        }
    }

    var renewalDetail: String {
        switch self {
        case .weekly: "1 week · Renews automatically"
        case .monthly: "1 month · Renews automatically"
        case .yearly: "1 year · Renews automatically"
        case .lifetime: "One-time purchase · Does not auto-renew"
        }
    }

    func matches(packageIdentifier: String, productIdentifier: String) -> Bool {
        let packageID = packageIdentifier.lowercased()
        let productID = productIdentifier.lowercased()
        // A known product identifier belongs to exactly one plan, even if the package name disagrees.
        if let owner = Self.allCases.first(where: { $0.storeProductIDs.contains(productID) }) {
            return owner == self
        }
        return packageIdentifiers.contains(where: { $0 == packageID })
    }
}

enum PlusPlanCopy {
    static func priceLine(kind: PlusPlanKind, localizedPrice: String?) -> String {
        let price = localizedPrice?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !price.isEmpty else { return kind.fallbackPriceLine }
        switch kind {
        case .weekly: return "\(price)/week"
        case .monthly: return "\(price)/month"
        case .yearly: return "\(price)/year"
        case .lifetime: return "\(price) one-time"
        }
    }

    /// Trial phrase for a subscription. Uses the store intro length when RevenueCat provides one.
    static func trialText(kind: PlusPlanKind, storeTrialDays: Int?) -> String? {
        guard kind.includesFreeTrial else { return nil }
        let days = storeTrialDays ?? 7
        guard days > 0 else { return "7-day free trial" }
        return "\(days)-day free trial"
    }

    static func purchaseButtonTitle(kind: PlusPlanKind, trialText: String?, testStore: Bool) -> String {
        let title = kind == .lifetime ? "Get lifetime access" : "Start \(trialText ?? "7-day free trial")"
        return testStore ? "Test: \(title)" : title
    }

    static func purchaseDisclosure(kind: PlusPlanKind, priceLine: String, trialText: String?) -> String {
        if kind == .lifetime {
            return "\(kind.title) is a one-time purchase of \(priceLine). It does not auto-renew and is not a subscription. Payment is charged to your Apple ID at confirmation."
        }
        let trial = trialText ?? "7-day free trial"
        return "\(kind.title) (\(kind.lengthLabel)) includes a \(trial), then \(priceLine). The subscription renews automatically unless you cancel at least 24 hours before the end of the trial or current period. Your Apple ID is charged when the free trial ends, or at confirmation if you are not eligible for a trial, and again within 24 hours before each renewal at \(priceLine). Manage or cancel anytime in your Apple ID account settings. Any unused portion of a free trial is forfeited when you purchase a subscription."
    }

    /// Always-visible terms. Prices for the selected plan are repeated beside the purchase button.
    static let renewalFooter = "Weekly, Monthly, and Yearly are auto-renewable subscriptions with a 7-day free trial for eligible new subscribers. After the trial, the plan renews automatically at the price shown unless you cancel at least 24 hours before the trial ends. Payment is charged to your Apple ID when the trial ends and within 24 hours before each renewal. Lifetime is a one-time purchase and does not auto-renew. Manage or cancel subscriptions in your Apple ID account settings. Any unused portion of a free trial is forfeited when you purchase a subscription."
}

/// Remembers that a new athlete still needs the paywall before the main app.
enum PostOnboardingPaywallGate {
    static let pendingKey = "hybrid.plus.pendingPostOnboardingPaywall"

    static func isPending(_ defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: pendingKey)
    }
    static func markPending(_ defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: pendingKey)
    }
    static func clear(_ defaults: UserDefaults = .standard) {
        defaults.set(false, forKey: pendingKey)
    }
}
