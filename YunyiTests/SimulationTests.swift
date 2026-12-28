import XCTest
@testable import Yunyi

final class SimulationTests: XCTestCase {
    func testNewGameStartsWithCashAndShortRangePlane() {
        let state = Simulation.newGame(airlineName: "云翼航空", hubId: "sha")
        XCTAssertEqual(state.cash, 500_000)
        XCTAssertEqual(state.aircraft.count, 1)
        XCTAssertEqual(state.aircraft[0].typeId, Catalog.starterTypeId)
        XCTAssertEqual(state.aircraft[0].layout, .standard)
        XCTAssertTrue(state.aircraft[0].starter)
        XCTAssertEqual(Catalog.aircraftType(Catalog.starterTypeId).rangeKm, 1_300)
    }

    func testTokyoIsOutOfStarterRangeFromShanghai() {
        let state = Simulation.newGame(airlineName: "云翼航空", hubId: "sha")
        let reason = Simulation.canOpenRoute(state: state, destinationId: "nrt", aircraftId: state.aircraft[0].id)
        XCTAssertNotNil(reason)
        XCTAssertTrue(reason?.contains("航程不够") == true)
    }

    func testQingdaoRouteCanOpenAndSettle() throws {
        var state = Simulation.newGame(airlineName: "云翼航空", hubId: "sha")
        let fare = Catalog.marketFare(
            distanceKm: Catalog.distanceKm(from: Catalog.airport("sha"), to: Catalog.airport("tao")),
            business: false
        )
        try Simulation.openRoute(
            state: &state,
            destinationId: "tao",
            aircraftId: state.aircraft[0].id,
            weeklyFlights: 12,
            economyFare: fare,
            businessFare: fare * 2
        )
        XCTAssertEqual(state.routes.count, 1)
        Simulation.advanceWeek(state: &state)
        XCTAssertEqual(state.week, 2)
        XCTAssertNotNil(state.lastReport)
        XCTAssertEqual(state.lastReport?.routes.count, 1)
        XCTAssertGreaterThan(state.lastReport?.routes[0].passengers ?? 0, 0)
        XCTAssertFalse(state.ratingHistory.isEmpty)
    }

    func testComfortRefitCostsCashAndGroundsPlane() throws {
        var state = Simulation.newGame(airlineName: "云翼航空", hubId: "sha")
        try Simulation.refit(state: &state, aircraftId: state.aircraft[0].id, layout: .comfort)
        XCTAssertEqual(state.cash, 500_000 - CabinLayout.comfort.refitCost)
        XCTAssertEqual(state.aircraft[0].layout, .comfort)
        XCTAssertEqual(state.aircraft[0].groundedWeeks, 1)
        XCTAssertGreaterThan(CabinLayout.comfort.comfortScore, CabinLayout.highDensity.comfortScore)
        XCTAssertLessThan(CabinLayout.comfort.economySeats, CabinLayout.highDensity.economySeats)
    }

    func testHighDensityHasLowerComfortThanComfortLayout() {
        XCTAssertLessThan(CabinLayout.highDensity.comfortScore, CabinLayout.standard.comfortScore)
        XCTAssertGreaterThan(CabinLayout.highDensity.economySeats, CabinLayout.comfort.economySeats)
    }

    func testLargerAircraftKeepsCabinRatios() {
        let narrow = Catalog.aircraftType("yn160")
        XCTAssertEqual(CabinLayout.standard.economySeats(on: narrow), 160)
        XCTAssertGreaterThan(CabinLayout.highDensity.economySeats(on: narrow), 160)
        XCTAssertLessThan(CabinLayout.comfort.economySeats(on: narrow), 160)
        XCTAssertGreaterThan(CabinLayout.comfort.refitCost(on: narrow), CabinLayout.comfort.refitCost)
    }

    func testCuttingFareWinsBackPassengers() throws {
        let market = Catalog.marketFare(
            distanceKm: Catalog.distanceKm(from: Catalog.airport("sha"), to: Catalog.airport("tao")),
            business: false
        )
        let expensive = settledQingdao(fare: Int(Double(market) * 1.55))
        let fair = settledQingdao(fare: market)
        XCTAssertGreaterThan(fair.passengers, expensive.passengers)
        XCTAssertGreaterThan(fair.playerShare, expensive.playerShare)
        XCTAssertFalse(expensive.rivalText.isEmpty)
    }

    func testFareCanBeChangedAfterOpening() throws {
        var state = Simulation.newGame(airlineName: "云翼航空", hubId: "sha")
        let plane = state.aircraft[0].id
        try Simulation.openRoute(
            state: &state,
            destinationId: "tao",
            aircraftId: plane,
            weeklyFlights: 10,
            economyFare: 900,
            businessFare: 1_800
        )
        let routeId = state.routes[0].id
        try Simulation.updateRoute(
            state: &state,
            routeId: routeId,
            aircraftId: plane,
            weeklyFlights: 8,
            economyFare: 640,
            businessFare: 1_400
        )
        XCTAssertEqual(state.routes[0].economyFare, 640)
        XCTAssertEqual(state.routes[0].weeklyFlights, 8)
        XCTAssertFalse(state.rivals.isEmpty)
    }

    func testOnePlaneCannotCoverUnlimitedRoutes() throws {
        var state = Simulation.newGame(airlineName: "云翼航空", hubId: "sha")
        let plane = state.aircraft[0].id
        let destinations = ["hgh", "nkg", "tao", "wuh", "xmn", "foc", "ngb", "wnz", "hfe", "tna"]
        var opened = 0
        var blocked = false
        for destination in destinations {
            do {
                try Simulation.openRoute(
                    state: &state,
                    destinationId: destination,
                    aircraftId: plane,
                    weeklyFlights: 21,
                    economyFare: 500,
                    businessFare: 1_000
                )
                opened += 1
            } catch {
                blocked = true
                XCTAssertTrue(error.localizedDescription.contains("飞时不够"))
                break
            }
        }
        XCTAssertGreaterThan(opened, 0)
        XCTAssertTrue(blocked)
    }

    func testSaveWithoutRivalsStillLoads() throws {
        let state = Simulation.newGame(airlineName: "云翼航空", hubId: "sha")
        let data = try JSONEncoder().encode(state)
        var object = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        object.removeValue(forKey: "rivals")
        let stripped = try JSONSerialization.data(withJSONObject: object)
        let loaded = try JSONDecoder().decode(GameState.self, from: stripped)
        XCTAssertEqual(loaded.cash, 500_000)
        XCTAssertTrue(loaded.rivals.isEmpty)
    }

    private func settledQingdao(fare: Int) -> RouteWeekResult {
        var state = Simulation.newGame(airlineName: "云翼航空", hubId: "sha")
        try! Simulation.openRoute(
            state: &state,
            destinationId: "tao",
            aircraftId: state.aircraft[0].id,
            weeklyFlights: 12,
            economyFare: fare,
            businessFare: fare * 2
        )
        Simulation.advanceWeek(state: &state)
        return state.lastReport!.routes[0]
    }
}
