import SwiftUI

struct OpenRouteView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dismiss) private var dismiss

    @State private var destinationId = ""
    @State private var aircraftId: UUID?
    @State private var weeklyFlights = 12.0
    @State private var economyFare = 420.0
    @State private var businessFare = 900.0
    @State private var didOpen = false

    var body: some View {
        let state = store.state!
        VStack(alignment: .leading, spacing: 16) {
            Text("开通航线").font(.title2.weight(.semibold))
            Picker("目的地", selection: $destinationId) {
                Text("选择城市").tag("")
                ForEach(availableDestinations(state)) { airport in
                    Text(destinationLabel(state, airport)).tag(airport.id)
                }
            }
            Picker("执飞机", selection: Binding(
                get: { aircraftId ?? state.aircraft.first?.id },
                set: { aircraftId = $0 }
            )) {
                ForEach(state.aircraft) { plane in
                    Text("\(plane.name) · \(plane.layout.title)").tag(Optional(plane.id))
                }
            }
            HStack {
                Text("每周班次 \(Int(weeklyFlights))")
                Slider(value: $weeklyFlights, in: 4...21, step: 1)
            }
            HStack {
                Text("经济舱票价 \(Money.yuan(Int(economyFare)))")
                Slider(value: $economyFare, in: 120...1_600, step: 10)
            }
            if let plane = selectedAircraft(state), plane.layout.businessSeats(on: Catalog.aircraftType(plane.typeId)) > 0 {
                HStack {
                    Text("商务舱票价 \(Money.yuan(Int(businessFare)))")
                    Slider(value: $businessFare, in: 300...3_200, step: 20)
                }
            }

            if let preview = preview(state) {
                GroupBox("开航预估") {
                    VStack(alignment: .leading, spacing: 6) {
                        LabeledContent("预估客座率", value: String(format: "%.0f%%", preview.loadFactor * 100))
                        LabeledContent("预估周收入", value: Money.yuan(preview.revenue))
                        LabeledContent("预估航线成本", value: Money.yuan(preview.cost))
                        LabeledContent("预估航线利润", value: Money.yuan(preview.profit))
                        Text("预估不含总部和飞机周固定费用。新航线前几周客座率会更低。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(6)
                }
            } else if !didOpen, !destinationId.isEmpty, let aircraftId = aircraftId ?? state.aircraft.first?.id,
                      let reason = Simulation.scheduleProblem(state: state, destinationId: destinationId, aircraftId: aircraftId, weeklyFlights: Int(weeklyFlights)) {
                Text(reason).foregroundStyle(.red)
            }

            Spacer()
            HStack {
                Spacer()
                Button("取消") { dismiss() }
                Button("确认开航") {
                    guard let aircraftId = aircraftId ?? state.aircraft.first?.id else { return }
                    store.openRoute(
                        destinationId: destinationId,
                        aircraftId: aircraftId,
                        weeklyFlights: Int(weeklyFlights),
                        economyFare: Int(economyFare),
                        businessFare: Int(businessFare)
                    )
                    if store.alertText == nil {
                        didOpen = true
                        dismiss()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(destinationId.isEmpty || preview(state) == nil)
            }
        }
        .padding(24)
        .onAppear {
            aircraftId = state.aircraft.first?.id
            if let first = availableDestinations(state).first(where: { airport in
                guard let aircraftId = state.aircraft.first?.id else { return false }
                return Simulation.scheduleProblem(state: state, destinationId: airport.id, aircraftId: aircraftId, weeklyFlights: 12) == nil
            }) {
                destinationId = first.id
                applyMarketFare(state, destinationId: first.id)
            }
        }
        .onChange(of: destinationId) { _, newValue in
            applyMarketFare(state, destinationId: newValue)
        }
    }

    private func availableDestinations(_ state: GameState) -> [Airport] {
        Catalog.airports.filter { $0.id != state.hubId }
    }

    private func destinationLabel(_ state: GameState, _ airport: Airport) -> String {
        let distance = Int(Catalog.distanceKm(from: Catalog.airport(state.hubId), to: airport))
        return "\(airport.name) \(airport.code) · \(distance) 公里"
    }

    private func selectedAircraft(_ state: GameState) -> Aircraft? {
        let id = aircraftId ?? state.aircraft.first?.id
        return state.aircraft.first { $0.id == id }
    }

    private func preview(_ state: GameState) -> RouteWeekResult? {
        guard let aircraftId = aircraftId ?? state.aircraft.first?.id, !destinationId.isEmpty else { return nil }
        guard Simulation.scheduleProblem(
            state: state,
            destinationId: destinationId,
            aircraftId: aircraftId,
            weeklyFlights: Int(weeklyFlights)
        ) == nil else { return nil }
        return Simulation.preview(
            state: state,
            destinationId: destinationId,
            aircraftId: aircraftId,
            weeklyFlights: Int(weeklyFlights),
            economyFare: Int(economyFare),
            businessFare: Int(businessFare)
        )
    }

    private func applyMarketFare(_ state: GameState, destinationId: String) {
        guard !destinationId.isEmpty else { return }
        let distance = Catalog.distanceKm(from: Catalog.airport(state.hubId), to: Catalog.airport(destinationId))
        economyFare = Double(Catalog.marketFare(distanceKm: distance, business: false))
        businessFare = Double(Catalog.marketFare(distanceKm: distance, business: true))
    }
}
