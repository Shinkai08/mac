import SwiftUI

struct MapPane: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        let state = store.state!
        HStack(spacing: 0) {
            RouteMapView(state: state, selectedRouteId: store.selectedRouteId)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            routeInspector(state)
                .frame(width: 400)
        }
    }

    @ViewBuilder
    private func routeInspector(_ state: GameState) -> some View {
        if let route = state.routes.first(where: { $0.id == store.selectedRouteId }) ?? state.routes.first {
            RouteEditor(route: route)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text("还没有航线")
                    .font(.title3.weight(.semibold))
                Text("点右上角「开航线」。灰色城市超出当前飞机航程，要等换更大的飞机才能飞。")
                    .foregroundStyle(.secondary)
            }
            .padding(18)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

struct RouteMapView: View {
    let state: GameState
    let selectedRouteId: UUID?

    var body: some View {
        GeometryReader { geo in
            let points = projected(in: geo.size)
            ZStack {
                Color(nsColor: .controlBackgroundColor)
                Canvas { context, size in
                    for route in state.routes {
                        guard let from = points[state.hubId], let to = points[route.destinationId] else { continue }
                        var path = Path()
                        path.move(to: from)
                        let mid = CGPoint(x: (from.x + to.x) / 2, y: min(from.y, to.y) - 28)
                        path.addQuadCurve(to: to, control: mid)
                        let selected = route.id == selectedRouteId
                        context.stroke(path, with: .color(selected ? .accentColor : .secondary), lineWidth: selected ? 2.5 : 1.4)
                    }
                }
                ForEach(Catalog.airports) { airport in
                    if let point = points[airport.id] {
                        airportDot(airport, at: point)
                    }
                }
            }
        }
    }

    private func airportDot(_ airport: Airport, at point: CGPoint) -> some View {
        let hub = Catalog.airport(state.hubId)
        let range = state.aircraft.map { Catalog.aircraftType($0.typeId).rangeKm }.max() ?? 1_300
        let reachable = airport.id == state.hubId || Catalog.distanceKm(from: hub, to: airport) <= range
        let opened = state.routes.contains { $0.destinationId == airport.id }
        return VStack(spacing: 2) {
            Circle()
                .fill(airport.id == state.hubId ? Color.accentColor : (opened ? Color.green : (reachable ? Color.primary : Color.gray.opacity(0.45))))
                .frame(width: airport.id == state.hubId ? 12 : 8, height: airport.id == state.hubId ? 12 : 8)
            Text(airport.code)
                .font(.caption2)
                .foregroundStyle(reachable ? .primary : .secondary)
        }
        .position(point)
    }

    private func projected(in size: CGSize) -> [String: CGPoint] {
        let lats = Catalog.airports.map(\.latitude)
        let lons = Catalog.airports.map(\.longitude)
        let minLat = (lats.min() ?? 0) - 2
        let maxLat = (lats.max() ?? 1) + 2
        let minLon = (lons.min() ?? 0) - 2
        let maxLon = (lons.max() ?? 1) + 2
        var result: [String: CGPoint] = [:]
        for airport in Catalog.airports {
            let x = (airport.longitude - minLon) / (maxLon - minLon)
            let y = 1 - (airport.latitude - minLat) / (maxLat - minLat)
            result[airport.id] = CGPoint(x: 28 + x * (size.width - 56), y: 28 + y * (size.height - 56))
        }
        return result
    }
}

private struct RouteEditor: View {
    @EnvironmentObject private var store: GameStore
    let route: Route

    @State private var aircraftId: UUID?
    @State private var weeklyFlights = 12.0
    @State private var economyFare = 420.0
    @State private var businessFare = 900.0

    var body: some View {
        let state = store.state!
        let dest = Catalog.airport(route.destinationId)
        let hub = Catalog.airport(state.hubId)
        let distance = Catalog.distanceKm(from: hub, to: dest)
        let selectedId = aircraftId ?? route.aircraftId
        let aircraft = state.aircraft.first { $0.id == selectedId }
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("\(hub.name) → \(dest.name)")
                    .font(.title3.weight(.semibold))
                Text("\(Int(distance)) 公里 · 市场价约 \(Money.yuan(Catalog.marketFare(distanceKm: distance, business: false)))")
                    .foregroundStyle(.secondary)

                Picker("执飞机", selection: Binding(
                    get: { selectedId },
                    set: { aircraftId = $0 }
                )) {
                    ForEach(state.aircraft) { plane in
                        Text("\(plane.name) · \(plane.layout.title)").tag(plane.id)
                    }
                }
                HStack {
                    Text("每周班次 \(Int(weeklyFlights))")
                    Slider(value: $weeklyFlights, in: 4...21, step: 1)
                }
                HStack {
                    Text("经济舱 \(Money.yuan(Int(economyFare)))")
                    Slider(value: $economyFare, in: 120...1_600, step: 10)
                }
                if let aircraft, aircraft.layout.businessSeats(on: Catalog.aircraftType(aircraft.typeId)) > 0 {
                    HStack {
                        Text("商务舱 \(Money.yuan(Int(businessFare)))")
                        Slider(value: $businessFare, in: 300...3_200, step: 20)
                    }
                }

                if let preview = Simulation.preview(
                    state: state,
                    destinationId: route.destinationId,
                    aircraftId: selectedId,
                    weeklyFlights: Int(weeklyFlights),
                    economyFare: Int(economyFare),
                    businessFare: Int(businessFare),
                    ignoring: route.id,
                    ageWeeks: route.ageWeeks
                ) {
                    LabeledContent("调整后预估客座率", value: String(format: "%.0f%%", preview.loadFactor * 100))
                    LabeledContent("调整后预估利润", value: Money.yuan(preview.profit))
                    LabeledContent("预估市场份额", value: String(format: "%.0f%%", preview.playerShare * 100))
                    Text(preview.rivalText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("预估按这条航线已经飞过的周数计算，不含总部和飞机周固定费用。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else if let reason = Simulation.scheduleProblem(
                    state: state,
                    destinationId: route.destinationId,
                    aircraftId: selectedId,
                    weeklyFlights: Int(weeklyFlights),
                    ignoring: route.id
                ) {
                    Text(reason).foregroundStyle(.red)
                }

                HStack {
                    Button("保存调整") {
                        store.updateRoute(
                            routeId: route.id,
                            aircraftId: selectedId,
                            weeklyFlights: Int(weeklyFlights),
                            economyFare: Int(economyFare),
                            businessFare: Int(businessFare)
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(Simulation.preview(
                        state: state,
                        destinationId: route.destinationId,
                        aircraftId: selectedId,
                        weeklyFlights: Int(weeklyFlights),
                        economyFare: Int(economyFare),
                        businessFare: Int(businessFare),
                        ignoring: route.id,
                        ageWeeks: route.ageWeeks
                    ) == nil)
                    Button("停航", role: .destructive) {
                        store.closeRoute(routeId: route.id)
                    }
                }

                if let last = state.lastReport?.routes.first(where: { $0.routeId == route.id }) {
                    Divider()
                    if last.flown {
                        LabeledContent("上旅客座率", value: String(format: "%.0f%%", last.loadFactor * 100))
                        LabeledContent("上周利润", value: Money.yuan(last.profit))
                        LabeledContent("上周评分", value: String(format: "%.1f", last.rating.overall))
                        LabeledContent("上周份额", value: String(format: "%.0f%%", last.playerShare * 100))
                        Text(last.rating.review)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    } else {
                        Text(last.rivalText).foregroundStyle(.orange)
                    }
                } else {
                    Text("推进一周后，这里会显示客座率、利润和乘客短评。亏损时可以调价、改班次或换飞机。")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(18)
        }
        .onAppear { load(route) }
        .onChange(of: route.id) { _, _ in load(route) }
    }

    private func load(_ route: Route) {
        aircraftId = route.aircraftId
        weeklyFlights = Double(route.weeklyFlights)
        economyFare = Double(route.economyFare)
        businessFare = Double(route.businessFare)
    }
}
