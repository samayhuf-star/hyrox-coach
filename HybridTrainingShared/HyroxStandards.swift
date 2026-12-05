import Foundation

/// Distances follow full HYROX race formats; loads are representative division targets in kilograms.
struct HyroxStationPrescription: Sendable, Equatable {
    let station: HyroxStation
    let distanceMeters: Double?
    let repetitions: Int?
    let loadKg: Double
    let carryLoadPerHandKg: Double?

    var exerciseID: String { station.exerciseID }
}

enum HyroxStandards {
    static let runMeters = 1000.0

    static func prescription(division: HyroxDivision, station: HyroxStation) -> HyroxStationPrescription {
        let key = division.standardsKey
        let loads = loadTable[key] ?? loadTable[.openMen]!
        switch station {
        case .skiErg:
            return .init(station: station, distanceMeters: 1000, repetitions: nil, loadKg: 0, carryLoadPerHandKg: nil)
        case .sledPush:
            return .init(station: station, distanceMeters: 50, repetitions: nil, loadKg: loads.sledPush, carryLoadPerHandKg: nil)
        case .sledPull:
            return .init(station: station, distanceMeters: 50, repetitions: nil, loadKg: loads.sledPull, carryLoadPerHandKg: nil)
        case .burpeeBroadJump:
            return .init(station: station, distanceMeters: 80, repetitions: nil, loadKg: 0, carryLoadPerHandKg: nil)
        case .row:
            return .init(station: station, distanceMeters: 1000, repetitions: nil, loadKg: 0, carryLoadPerHandKg: nil)
        case .farmersCarry:
            return .init(station: station, distanceMeters: 200, repetitions: nil, loadKg: 0, carryLoadPerHandKg: loads.carryPerHand)
        case .sandbagLunges:
            return .init(station: station, distanceMeters: 100, repetitions: nil, loadKg: loads.sandbag, carryLoadPerHandKg: nil)
        case .wallBalls:
            return .init(station: station, distanceMeters: nil, repetitions: 100, loadKg: loads.wallBall, carryLoadPerHandKg: nil)
        }
    }

    static func raceRehearsalSteps(division: HyroxDivision, equipmentRaw: Set<String>) -> [(run: Bool, step: HyroxStationPrescription)] {
        var items: [(Bool, HyroxStationPrescription)] = []
        for station in HyroxStation.raceOrder {
            items.append((true, runStep()))
            let rx = prescription(division: division, station: station)
            if equipmentAllows(rx, equipmentRaw: equipmentRaw) {
                items.append((false, rx))
            } else {
                items.append((false, substitute(for: station)))
            }
        }
        return items.map { ($0.0, $0.1) }
    }

    private static func runStep() -> HyroxStationPrescription {
        .init(station: .skiErg, distanceMeters: runMeters, repetitions: nil, loadKg: 0, carryLoadPerHandKg: nil)
    }

    private struct DivisionLoads {
        let sledPush: Double
        let sledPull: Double
        let carryPerHand: Double
        let sandbag: Double
        let wallBall: Double
    }

    private static let loadTable: [HyroxDivision: DivisionLoads] = [
        .openMen: .init(sledPush: 152, sledPull: 103, carryPerHand: 24, sandbag: 20, wallBall: 6),
        .openWomen: .init(sledPush: 102, sledPull: 78, carryPerHand: 16, sandbag: 10, wallBall: 4),
        .proMen: .init(sledPush: 202, sledPull: 153, carryPerHand: 32, sandbag: 30, wallBall: 9),
        .proWomen: .init(sledPush: 152, sledPull: 103, carryPerHand: 24, sandbag: 20, wallBall: 6),
        .doublesMen: .init(sledPush: 152, sledPull: 103, carryPerHand: 24, sandbag: 20, wallBall: 6),
        .doublesWomen: .init(sledPush: 102, sledPull: 78, carryPerHand: 16, sandbag: 10, wallBall: 4),
    ]

    private static func equipmentAllows(_ rx: HyroxStationPrescription, equipmentRaw: Set<String>) -> Bool {
        switch rx.station {
        case .skiErg: return equipmentRaw.contains("skiErg")
        case .sledPush, .sledPull: return equipmentRaw.contains("sled")
        case .row: return equipmentRaw.contains("rower")
        case .farmersCarry: return equipmentRaw.contains("kettlebell")
        case .sandbagLunges: return equipmentRaw.contains("sandbag")
        case .wallBalls: return equipmentRaw.contains("wallBall")
        case .burpeeBroadJump: return true
        }
    }

    private static func substitute(for station: HyroxStation) -> HyroxStationPrescription {
        switch station {
        case .skiErg: .init(station: station, distanceMeters: nil, repetitions: nil, loadKg: 0, carryLoadPerHandKg: nil)
        default:
            .init(station: station, distanceMeters: 80, repetitions: 12, loadKg: 0, carryLoadPerHandKg: nil)
        }
    }
}
