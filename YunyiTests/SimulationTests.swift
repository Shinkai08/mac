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
}
