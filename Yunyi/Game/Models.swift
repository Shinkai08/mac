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
        economySeats(onStandardSeats: 70)
    }

    var businessSeats: Int {
        businessSeats(onStandardSeats: 70)
    }

    var cargoTons: Double {
        cargoTons(onStandardSeats: 70)
    }

    func economySeats(on type: AircraftType) -> Int {
        economySeats(onStandardSeats: type.seatsHint)
    }

    func businessSeats(on type: AircraftType) -> Int {
        businessSeats(onStandardSeats: type.seatsHint)
    }

    func cargoTons(on type: AircraftType) -> Double {
        cargoTons(onStandardSeats: type.seatsHint)
    }

    func refitCost(on type: AircraftType) -> Int {
        let scaled = Double(refitCost) * Double(type.seatsHint) / 70
        return Int((scaled / 1_000).rounded()) * 1_000
    }

    private func economySeats(onStandardSeats seats: Int) -> Int {
        let ratio: Double
        switch self {
        case .highDensity: ratio = 78.0 / 70.0
        case .standard: ratio = 1
        case .comfort: ratio = 60.0 / 70.0
        case .twoCabin: ratio = 52.0 / 70.0
        case .mixedCargo: ratio = 44.0 / 70.0
        }
        return max(1, Int((Double(seats) * ratio).rounded()))
    }

    private func businessSeats(onStandardSeats seats: Int) -> Int {
        guard self == .twoCabin else { return 0 }
        return max(1, Int((Double(seats) * 8.0 / 70.0).rounded()))
    }

    private func cargoTons(onStandardSeats seats: Int) -> Double {
        let base = self == .mixedCargo ? 2.4 : 0.6
        return base * Double(seats) / 70.0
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
    var weeklyHours: Double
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
    var playerShare: Double
    var rivalText: String
    var flown: Bool

    init(
        id: UUID,
        routeId: UUID,
        destinationName: String,
        passengers: Int,
        cargoTons: Double,
        loadFactor: Double,
        revenue: Int,
        cost: Int,
        profit: Int,
        rating: PassengerRating,
        playerShare: Double = 1,
        rivalText: String = "",
        flown: Bool = true
    ) {
        self.id = id
        self.routeId = routeId
        self.destinationName = destinationName
        self.passengers = passengers
        self.cargoTons = cargoTons
        self.loadFactor = loadFactor
        self.revenue = revenue
        self.cost = cost
        self.profit = profit
        self.rating = rating
        self.playerShare = playerShare
        self.rivalText = rivalText
        self.flown = flown
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        routeId = try container.decode(UUID.self, forKey: .routeId)
        destinationName = try container.decode(String.self, forKey: .destinationName)
        passengers = try container.decode(Int.self, forKey: .passengers)
        cargoTons = try container.decode(Double.self, forKey: .cargoTons)
        loadFactor = try container.decode(Double.self, forKey: .loadFactor)
        revenue = try container.decode(Int.self, forKey: .revenue)
        cost = try container.decode(Int.self, forKey: .cost)
        profit = try container.decode(Int.self, forKey: .profit)
        rating = try container.decode(PassengerRating.self, forKey: .rating)
        playerShare = try container.decodeIfPresent(Double.self, forKey: .playerShare) ?? 1
        rivalText = try container.decodeIfPresent(String.self, forKey: .rivalText) ?? ""
        flown = try container.decodeIfPresent(Bool.self, forKey: .flown) ?? true
    }
}

struct RivalFlight: Identifiable, Codable, Hashable {
    var id: String { airline + "-" + destinationId }
    var airline: String
    var destinationId: String
    var economyFare: Int
    var weeklyFlights: Int
    var rating: Double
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
    var rivals: [RivalFlight]

    init(
        airlineName: String,
        hubId: String,
        week: Int,
        cash: Int,
        reputation: Double,
        service: ServiceLevel,
        aircraft: [Aircraft],
        routes: [Route],
        lastReport: WeekReport?,
        ratingHistory: [PassengerRating],
        loanUsed: Bool,
        insolventWeeks: Int,
        bankrupt: Bool,
        fuelPrice: Double,
        seed: UInt64,
        rivals: [RivalFlight] = []
    ) {
        self.airlineName = airlineName
        self.hubId = hubId
        self.week = week
        self.cash = cash
        self.reputation = reputation
        self.service = service
        self.aircraft = aircraft
        self.routes = routes
        self.lastReport = lastReport
        self.ratingHistory = ratingHistory
        self.loanUsed = loanUsed
        self.insolventWeeks = insolventWeeks
        self.bankrupt = bankrupt
        self.fuelPrice = fuelPrice
        self.seed = seed
        self.rivals = rivals
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        airlineName = try container.decode(String.self, forKey: .airlineName)
        hubId = try container.decode(String.self, forKey: .hubId)
        week = try container.decode(Int.self, forKey: .week)
        cash = try container.decode(Int.self, forKey: .cash)
        reputation = try container.decode(Double.self, forKey: .reputation)
        service = try container.decode(ServiceLevel.self, forKey: .service)
        aircraft = try container.decode([Aircraft].self, forKey: .aircraft)
        routes = try container.decode([Route].self, forKey: .routes)
        lastReport = try container.decodeIfPresent(WeekReport.self, forKey: .lastReport)
        ratingHistory = try container.decode([PassengerRating].self, forKey: .ratingHistory)
        loanUsed = try container.decode(Bool.self, forKey: .loanUsed)
        insolventWeeks = try container.decode(Int.self, forKey: .insolventWeeks)
        bankrupt = try container.decode(Bool.self, forKey: .bankrupt)
        fuelPrice = try container.decode(Double.self, forKey: .fuelPrice)
        seed = try container.decode(UInt64.self, forKey: .seed)
        rivals = try container.decodeIfPresent([RivalFlight].self, forKey: .rivals) ?? []
    }
}

enum GameError: LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let text): return text
        }
    }
}
