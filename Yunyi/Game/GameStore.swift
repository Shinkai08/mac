import Foundation
import SwiftUI

@MainActor
final class GameStore: ObservableObject {
    @Published var state: GameState?
    @Published var alertText: String?
    @Published var selectedRouteId: UUID?
    @Published var selectedAircraftId: UUID?

    private let saveURL: URL = {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Yunyi", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("save.json")
    }()

    init() {
        load()
    }

    var hub: Airport? {
        guard let state else { return nil }
        return Catalog.airport(state.hubId)
    }

    func start(name: String, hubId: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        state = Simulation.newGame(airlineName: trimmed.isEmpty ? "云翼航空" : trimmed, hubId: hubId)
        selectedAircraftId = state?.aircraft.first?.id
        selectedRouteId = nil
        save()
    }

    func reset() {
        state = nil
        selectedRouteId = nil
        selectedAircraftId = nil
        try? FileManager.default.removeItem(at: saveURL)
    }

    func openRoute(destinationId: String, aircraftId: UUID, weeklyFlights: Int, economyFare: Int, businessFare: Int) {
        guard var current = state else { return }
        do {
            try Simulation.openRoute(
                state: &current,
                destinationId: destinationId,
                aircraftId: aircraftId,
                weeklyFlights: weeklyFlights,
                economyFare: economyFare,
                businessFare: businessFare
            )
            state = current
            selectedRouteId = current.routes.last?.id
            save()
        } catch {
            alertText = error.localizedDescription
        }
    }

    func updateRoute(routeId: UUID, aircraftId: UUID, weeklyFlights: Int, economyFare: Int, businessFare: Int) {
        guard var current = state else { return }
        do {
            try Simulation.updateRoute(
                state: &current,
                routeId: routeId,
                aircraftId: aircraftId,
                weeklyFlights: weeklyFlights,
                economyFare: economyFare,
                businessFare: businessFare
            )
            state = current
            save()
        } catch {
            alertText = error.localizedDescription
        }
    }

    func closeRoute(routeId: UUID) {
        guard var current = state else { return }
        do {
            try Simulation.closeRoute(state: &current, routeId: routeId)
            state = current
            if selectedRouteId == routeId {
                selectedRouteId = current.routes.first?.id
            }
            save()
        } catch {
            alertText = error.localizedDescription
        }
    }

    func refit(aircraftId: UUID, layout: CabinLayout) {
        guard var current = state else { return }
        do {
            try Simulation.refit(state: &current, aircraftId: aircraftId, layout: layout)
            state = current
            save()
        } catch {
            alertText = error.localizedDescription
        }
    }

    func lease(typeId: String) {
        guard var current = state else { return }
        do {
            try Simulation.lease(state: &current, typeId: typeId)
            state = current
            selectedAircraftId = current.aircraft.last?.id
            save()
        } catch {
            alertText = error.localizedDescription
        }
    }

    func setService(_ level: ServiceLevel) {
        guard var current = state else { return }
        current.service = level
        state = current
        save()
    }

    func takeLoan() {
        guard var current = state else { return }
        do {
            try Simulation.takeLoan(state: &current)
            state = current
            save()
        } catch {
            alertText = error.localizedDescription
        }
    }

    func advanceWeek() {
        advance(weeks: 1)
    }

    func advance(weeks: Int) {
        guard var current = state, !current.bankrupt else { return }
        Simulation.advanceWeeks(state: &current, count: weeks)
        state = current
        save()
    }

    private func save() {
        guard let state else { return }
        do {
            let data = try JSONEncoder().encode(state)
            try data.write(to: saveURL, options: .atomic)
        } catch {
            alertText = "存档失败：\(error.localizedDescription)"
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: saveURL) else { return }
        state = try? JSONDecoder().decode(GameState.self, from: data)
        selectedAircraftId = state?.aircraft.first?.id
        selectedRouteId = state?.routes.first?.id
    }
}
