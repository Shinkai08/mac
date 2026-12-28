import Foundation

enum Simulation {
    static func newGame(airlineName: String, hubId: String, seed: UInt64 = 20261228) -> GameState {
        let plane = Aircraft(
            id: UUID(),
            name: "云雀 01",
            typeId: Catalog.starterTypeId,
            layout: .standard,
            groundedWeeks: 0,
            owned: true,
            starter: true
        )
        return GameState(
            airlineName: airlineName,
            hubId: hubId,
            week: 1,
            cash: Catalog.startingCash,
            reputation: 5.0,
            service: .standard,
            aircraft: [plane],
            routes: [],
            lastReport: nil,
            ratingHistory: [],
            loanUsed: false,
            insolventWeeks: 0,
            bankrupt: false,
            fuelPrice: 1.0,
            seed: seed
        )
    }

    static func preview(state: GameState, destinationId: String, aircraftId: UUID, weeklyFlights: Int, economyFare: Int, businessFare: Int) -> RouteWeekResult? {
        guard let aircraft = state.aircraft.first(where: { $0.id == aircraftId }) else { return nil }
        let route = Route(
            id: UUID(),
            destinationId: destinationId,
            aircraftId: aircraftId,
            weeklyFlights: weeklyFlights,
            economyFare: economyFare,
            businessFare: businessFare,
            ageWeeks: 4
        )
        return settleRoute(state: state, route: route, aircraft: aircraft, week: state.week, fuelPrice: state.fuelPrice, eventDelay: 0)
    }

    static func canOpenRoute(state: GameState, destinationId: String, aircraftId: UUID) -> String? {
        guard destinationId != state.hubId else { return "不能飞往总部所在城市。" }
        guard let aircraft = state.aircraft.first(where: { $0.id == aircraftId }) else { return "找不到这架飞机。" }
        if aircraft.groundedWeeks > 0 { return "这架飞机正在停场，暂时不能开新航线。" }
        if state.routes.contains(where: { $0.destinationId == destinationId }) { return "这条航线已经开通。" }
        let hub = Catalog.airport(state.hubId)
        let dest = Catalog.airport(destinationId)
        let type = Catalog.aircraftType(aircraft.typeId)
        let distance = Catalog.distanceKm(from: hub, to: dest)
        if distance > type.rangeKm {
            return "航程不够。当前飞机最远约 \(Int(type.rangeKm)) 公里，这条线约 \(Int(distance)) 公里。"
        }
        return nil
    }

    static func openRoute(state: inout GameState, destinationId: String, aircraftId: UUID, weeklyFlights: Int, economyFare: Int, businessFare: Int) throws {
        if let reason = canOpenRoute(state: state, destinationId: destinationId, aircraftId: aircraftId) {
            throw GameError.message(reason)
        }
        let flights = min(21, max(4, weeklyFlights))
        state.routes.append(
            Route(
                id: UUID(),
                destinationId: destinationId,
                aircraftId: aircraftId,
                weeklyFlights: flights,
                economyFare: max(80, economyFare),
                businessFare: max(160, businessFare),
                ageWeeks: 0
            )
        )
    }

    static func refit(state: inout GameState, aircraftId: UUID, layout: CabinLayout) throws {
        guard let index = state.aircraft.firstIndex(where: { $0.id == aircraftId }) else {
            throw GameError.message("找不到这架飞机。")
        }
        if state.aircraft[index].layout == layout {
            throw GameError.message("已经是这种座舱布局。")
        }
        if state.aircraft[index].groundedWeeks > 0 {
            throw GameError.message("飞机正在停场，完成后再改装。")
        }
        let cost = layout.refitCost
        guard state.cash >= cost else {
            throw GameError.message("现金不够支付改装费 \(Money.yuan(cost))。")
        }
        state.cash -= cost
        state.aircraft[index].layout = layout
        state.aircraft[index].groundedWeeks = 1
    }

    static func lease(state: inout GameState, typeId: String) throws {
        let type = Catalog.aircraftType(typeId)
        guard type.id != Catalog.starterTypeId else {
            throw GameError.message("开局机型不能再租一架同款。")
        }
        let deposit = type.weeklyLease * 2
        guard state.cash >= deposit else {
            throw GameError.message("租赁押金需要 \(Money.yuan(deposit))。")
        }
        state.cash -= deposit
        let count = state.aircraft.filter { $0.typeId == typeId }.count + 1
        state.aircraft.append(
            Aircraft(
                id: UUID(),
                name: "\(type.name) \(String(format: "%02d", count))",
                typeId: typeId,
                layout: .standard,
                groundedWeeks: 0,
                owned: false,
                starter: false
            )
        )
    }

    static func takeLoan(state: inout GameState) throws {
        guard !state.loanUsed else { throw GameError.message("紧急贷款只能用一次。") }
        state.cash += 200_000
        state.loanUsed = true
    }

    static func advanceWeek(state: inout GameState) {
        guard !state.bankrupt else { return }
        var rng = SeededGenerator(seed: state.seed &+ UInt64(state.week) &* 1_000_003)
        let event = rollEvent(week: state.week, rng: &rng)
        if let fuel = event.fuelMultiplier {
            state.fuelPrice = fuel
        } else {
            state.fuelPrice = min(1.35, max(0.88, state.fuelPrice + Double.random(in: -0.04...0.04, using: &rng)))
        }

        var results: [RouteWeekResult] = []
        var revenue = 0
        var cost = 0

        for index in state.routes.indices {
            guard let aircraft = state.aircraft.first(where: { $0.id == state.routes[index].aircraftId }) else { continue }
            if aircraft.groundedWeeks > 0 || event.groundAll { continue }
            let result = settleRoute(
                state: state,
                route: state.routes[index],
                aircraft: aircraft,
                week: state.week,
                fuelPrice: state.fuelPrice,
                eventDelay: event.delay
            )
            results.append(result)
            revenue += result.revenue
            cost += result.cost
            state.routes[index].ageWeeks += 1
            state.ratingHistory.append(result.rating)
        }

        for index in state.aircraft.indices {
            let type = Catalog.aircraftType(state.aircraft[index].typeId)
            if !state.aircraft[index].starter {
                cost += type.weeklyLease
            }
            cost += 4_500
            if state.aircraft[index].groundedWeeks > 0 {
                state.aircraft[index].groundedWeeks -= 1
            }
        }
        cost += 8_000

        let profit = revenue - cost
        state.cash += profit
        if state.cash < 0 {
            state.insolventWeeks += 1
        } else {
            state.insolventWeeks = 0
        }
        if state.insolventWeeks >= 2 {
            state.bankrupt = true
        }

        if let last = results.last {
            state.reputation = min(10, max(1, state.reputation * 0.7 + last.rating.overall * 0.3))
        }

        state.lastReport = WeekReport(
            week: state.week,
            revenue: revenue,
            cost: cost,
            profit: profit,
            cashAfter: state.cash,
            fuelPrice: state.fuelPrice,
            eventText: event.text,
            routes: results
        )
        state.week += 1
        if state.ratingHistory.count > 40 {
            state.ratingHistory.removeFirst(state.ratingHistory.count - 40)
        }
    }

    private static func settleRoute(
        state: GameState,
        route: Route,
        aircraft: Aircraft,
        week: Int,
        fuelPrice: Double,
        eventDelay: Double
    ) -> RouteWeekResult {
        let hub = Catalog.airport(state.hubId)
        let dest = Catalog.airport(route.destinationId)
        let type = Catalog.aircraftType(aircraft.typeId)
        let distance = Catalog.distanceKm(from: hub, to: dest)
        let layout = aircraft.layout
        let season = seasonFactor(week: week, destination: dest)
        let railPenalty = distance < 450 ? 0.72 : 1.0
        let maturity = min(1.0, 0.62 + Double(route.ageWeeks) * 0.06)
        let demand = 420 * hub.size * dest.size * (hub.tourism + dest.tourism) * 0.5 * season * railPenalty * maturity
        let market = Catalog.marketFare(distanceKm: distance, business: false)
        let fareRatio = Double(route.economyFare) / Double(max(market, 1))
        let fareScore = max(2.0, min(9.6, 10.2 - abs(fareRatio - 0.96) * 8.5))
        let comfort = layout.comfortScore
        let punctuality = max(4.0, 8.6 - eventDelay * 6 - (route.weeklyFlights > 16 ? 0.8 : 0) - (type.speedKmh < 600 ? 0.3 : 0))
        let service = state.service.score
        let overall = fareScore * 0.28 + comfort * 0.30 + punctuality * 0.22 + service * 0.20
        let ratingPull = 0.72 + overall / 20
        let competitorShare = competitorPressure(destination: dest, fareRatio: fareRatio)
        let captured = demand * ratingPull * (1 - competitorShare) * (fareRatio > 1.35 ? 0.55 : 1)
        let seats = (layout.economySeats + layout.businessSeats) * route.weeklyFlights
        let passengers = min(seats, max(0, Int(captured.rounded())))
        let load = seats == 0 ? 0 : Double(passengers) / Double(seats)
        let businessPax = min(layout.businessSeats * route.weeklyFlights, Int(Double(passengers) * dest.business * 0.12))
        let economyPax = max(0, passengers - businessPax)
        let ticket = economyPax * route.economyFare + businessPax * route.businessFare
        let cargo = layout.cargoTons * Double(route.weeklyFlights) * 0.55 * 180
        let revenue = ticket + Int(cargo.rounded())

        let blockHours = (distance / type.speedKmh) * Double(route.weeklyFlights) * 2
        let fuel = Int((distance * type.fuelPerKm * fuelPrice * Double(route.weeklyFlights) * 2).rounded())
        let landing = 1_800 * route.weeklyFlights * 2
        let crew = Int((blockHours * 420).rounded())
        let paxCost = passengers * state.service.costPerPassenger
        let cost = fuel + landing + crew + paxCost

        let rating = PassengerRating(
            fare: fareScore,
            comfort: comfort,
            punctuality: punctuality,
            service: service,
            overall: overall,
            review: reviewText(overall: overall, layout: layout, fareRatio: fareRatio),
            week: week
        )

        return RouteWeekResult(
            id: UUID(),
            routeId: route.id,
            destinationName: dest.name,
            passengers: passengers,
            cargoTons: layout.cargoTons * Double(route.weeklyFlights) * 0.55,
            loadFactor: load,
            revenue: revenue,
            cost: cost,
            profit: revenue - cost,
            rating: rating
        )
    }

    private static func competitorPressure(destination: Airport, fareRatio: Double) -> Double {
        let base = destination.size > 1.1 ? 0.22 : 0.10
        return min(0.45, base + max(0, fareRatio - 1.05) * 0.25)
    }

    private static func seasonFactor(week: Int, destination: Airport) -> Double {
        let phase = Double((week - 1) % 52) / 52 * .pi * 2
        return 1 + sin(phase) * 0.08 * destination.tourism
    }

    private static func reviewText(overall: Double, layout: CabinLayout, fareRatio: Double) -> String {
        if layout == .highDensity && overall < 6.8 {
            return "便宜是便宜，腿伸不开。下次能买到别的航班就不坐这班。"
        }
        if layout == .comfort && overall >= 7.8 {
            return "座位宽一点，落地也准时。票贵一些可以接受。"
        }
        if fareRatio > 1.25 {
            return "这条线票价偏高，座位却没有明显更好。"
        }
        if overall >= 8 {
            return "整体顺利，准点和客舱都还不错。"
        }
        if overall < 6 {
            return "这趟体验一般，舒适和准点都还有提升空间。"
        }
        return "中规中矩，价格和舒适都还过得去。"
    }

    private static func rollEvent(week: Int, rng: inout SeededGenerator) -> (text: String?, fuelMultiplier: Double?, delay: Double, groundAll: Bool) {
        let roll = Int.random(in: 0..<12, using: &rng)
        if week > 2 && roll == 0 {
            return ("本周燃油价格上涨。", 1.28, 0.05, false)
        }
        if week > 3 && roll == 1 {
            return ("沿海台风影响航班，部分班次延误。", nil, 0.22, false)
        }
        if roll == 2 {
            return ("旅游旺季，休闲航线需求上升。", nil, 0.02, false)
        }
        return (nil, nil, 0.04, false)
    }
}

enum Money {
    static func yuan(_ value: Int) -> String {
        let sign = value < 0 ? "-" : ""
        let absValue = abs(value)
        if absValue >= 10_000 {
            return "\(sign)¥\(String(format: "%.1f", Double(absValue) / 10_000))万"
        }
        return "\(sign)¥\(absValue)"
    }
}

struct SeededGenerator: RandomNumberGenerator {
    var seed: UInt64

    mutating func next() -> UInt64 {
        seed = seed &* 6_364_136_223_846_793_005 &+ 1
        return seed
    }
}
