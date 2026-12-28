import Foundation

enum CabinLayout: String, Codable, CaseIterable, Identifiable {
    case highDensity
    case standard
    case comfort
    case twoCabin
    case mixedCargo

    var id: String { rawValue }

    var title: String {
        switch self {
        case .highDensity: return "高密度经济舱"
        case .standard: return "标准经济舱"
        case .comfort: return "舒适经济舱"
        case .twoCabin: return "两舱布局"
        case .mixedCargo: return "客货混装"
        }
    }

    var summary: String {
        switch self {
        case .highDensity: return "座位更多，舒适偏低，适合低价短途。"
        case .standard: return "开局默认布局，没有明显短板。"
        case .comfort: return "座位更宽，舒适更高，满座收入上限更低。"
        case .twoCabin: return "保留商务舱，适合有商务客的城市对。"
        case .mixedCargo: return "减少座位换货舱，客运收入下降。"
        }
    }

    var economySeats: Int {
        switch self {
        case .highDensity: return 78
        case .standard: return 70
        case .comfort: return 60
        case .twoCabin: return 52
        case .mixedCargo: return 44
        }
    }

    var businessSeats: Int {
        self == .twoCabin ? 8 : 0
    }

    var cargoTons: Double {
        self == .mixedCargo ? 2.4 : 0.6
    }

    var comfortScore: Double {
        switch self {
        case .highDensity: return 4.8
        case .standard: return 7.0
        case .comfort: return 8.8
        case .twoCabin: return 8.1
        case .mixedCargo: return 6.6
        }
    }

    var refitCost: Int {
        switch self {
        case .highDensity: return 80_000
        case .standard: return 60_000
        case .comfort: return 120_000
        case .twoCabin: return 160_000
        case .mixedCargo: return 100_000
        }
    }
}

enum ServiceLevel: String, Codable, CaseIterable, Identifiable {
    case basic
    case standard
    case premium

    var id: String { rawValue }

    var title: String {
        switch self {
        case .basic: return "基础服务"
        case .standard: return "标准服务"
        case .premium: return "优选服务"
        }
    }

    var score: Double {
        switch self {
        case .basic: return 5.4
        case .standard: return 7.0
        case .premium: return 8.4
        }
    }

    var costPerPassenger: Int {
        switch self {
        case .basic: return 18
        case .standard: return 32
        case .premium: return 55
        }
    }
}

struct Airport: Identifiable, Hashable, Codable {
    var id: String
    var name: String
    var code: String
    var latitude: Double
    var longitude: Double
    var size: Double
    var tourism: Double
    var business: Double
    var hubEligible: Bool
}

struct AircraftType: Identifiable, Hashable, Codable {
    var id: String
    var name: String
    var seatsHint: Int
    var rangeKm: Double
    var fuelPerKm: Double
    var speedKmh: Double
    var leasePrice: Int
    var weeklyLease: Int
}

struct Aircraft: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var typeId: String
    var layout: CabinLayout
    var groundedWeeks: Int
    var owned: Bool
    var starter: Bool
}

struct Route: Identifiable, Codable, Hashable {
    var id: UUID
    var destinationId: String
    var aircraftId: UUID
    var weeklyFlights: Int
    var economyFare: Int
    var businessFare: Int
    var ageWeeks: Int
}

struct PassengerRating: Codable, Hashable {
    var fare: Double
    var comfort: Double
    var punctuality: Double
    var service: Double
    var overall: Double
    var review: String
    var week: Int
}

struct RouteWeekResult: Identifiable, Codable, Hashable {
    var id: UUID
    var routeId: UUID
    var destinationName: String
    var passengers: Int
    var cargoTons: Double
    var loadFactor: Double
    var revenue: Int
    var cost: Int
    var profit: Int
    var rating: PassengerRating
}

struct WeekReport: Codable, Hashable {
    var week: Int
    var revenue: Int
    var cost: Int
    var profit: Int
    var cashAfter: Int
    var fuelPrice: Double
    var eventText: String?
    var routes: [RouteWeekResult]
}

struct GameState: Codable {
    var airlineName: String
    var hubId: String
    var week: Int
    var cash: Int
    var reputation: Double
    var service: ServiceLevel
    var aircraft: [Aircraft]
    var routes: [Route]
    var lastReport: WeekReport?
    var ratingHistory: [PassengerRating]
    var loanUsed: Bool
    var insolventWeeks: Int
    var bankrupt: Bool
    var fuelPrice: Double
    var seed: UInt64
}

enum GameError: LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}
