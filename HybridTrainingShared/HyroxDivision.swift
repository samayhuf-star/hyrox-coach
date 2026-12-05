import Foundation

/// Race division for station standards (general training reference; not an official HYROX data feed).
enum HyroxDivision: String, Codable, CaseIterable, Identifiable, Sendable {
    case openMen
    case openWomen
    case proMen
    case proWomen
    case doublesMen
    case doublesWomen

    var id: String { rawValue }

    var title: String {
        switch self {
        case .openMen: "HYROX Open · Men"
        case .openWomen: "HYROX Open · Women"
        case .proMen: "HYROX Pro · Men"
        case .proWomen: "HYROX Pro · Women"
        case .doublesMen: "HYROX Doubles · Men"
        case .doublesWomen: "HYROX Doubles · Women"
        }
    }

    var shortTitle: String {
        switch self {
        case .openMen: "Open M"
        case .openWomen: "Open W"
        case .proMen: "Pro M"
        case .proWomen: "Pro W"
        case .doublesMen: "Doubles M"
        case .doublesWomen: "Doubles W"
        }
    }

    /// Uses Open prescriptions for doubles athlete loads in v1.
    var standardsKey: HyroxDivision {
        switch self {
        case .doublesMen: .openMen
        case .doublesWomen: .openWomen
        default: self
        }
    }
}

enum HyroxStation: String, Codable, CaseIterable, Identifiable, Sendable {
    case skiErg
    case sledPush
    case sledPull
    case burpeeBroadJump
    case row
    case farmersCarry
    case sandbagLunges
    case wallBalls

    var id: String { rawValue }

    var title: String {
        switch self {
        case .skiErg: "SkiErg"
        case .sledPush: "Sled push"
        case .sledPull: "Sled pull"
        case .burpeeBroadJump: "Burpee broad jump"
        case .row: "Row"
        case .farmersCarry: "Farmer’s carry"
        case .sandbagLunges: "Sandbag lunges"
        case .wallBalls: "Wall balls"
        }
    }

    var exerciseID: String {
        switch self {
        case .skiErg: "ski"
        case .sledPush: "sled"
        case .sledPull: "sledpull"
        case .burpeeBroadJump: "burpee"
        case .row: "row"
        case .farmersCarry: "carry"
        case .sandbagLunges: "sandbag"
        case .wallBalls: "wallball"
        }
    }

    static var raceOrder: [HyroxStation] {
        [.skiErg, .sledPush, .sledPull, .burpeeBroadJump, .row, .farmersCarry, .sandbagLunges, .wallBalls]
    }
}