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
                .frame(width: 300)
        }
    }

    @ViewBuilder
    private func routeInspector(_ state: GameState) -> some View {
        if let route = state.routes.first(where: { $0.id == store.selectedRouteId }) ?? state.routes.first {
            let dest = Catalog.airport(route.destinationId)
            let hub = Catalog.airport(state.hubId)
            let distance = Catalog.distanceKm(from: hub, to: dest)
            let aircraft = state.aircraft.first { $0.id == route.aircraftId }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(hub.name) → \(dest.name)")
                        .font(.title3.weight(.semibold))
                    Text("\(Int(distance)) 公里 · 每周 \(route.weeklyFlights) 班")
                        .foregroundStyle(.secondary)
                    if let aircraft {
                        Text("执飞机：\(aircraft.name) · \(aircraft.layout.title)")
                    }
                    LabeledContent("经济舱票价", value: Money.yuan(route.economyFare))
                    if (aircraft?.layout.businessSeats ?? 0) > 0 {
                        LabeledContent("商务舱票价", value: Money.yuan(route.businessFare))
                    }
                    if let last = state.lastReport?.routes.first(where: { $0.routeId == route.id }) {
                        Divider()
                        LabeledContent("上旅客座率", value: String(format: "%.0f%%", last.loadFactor * 100))
                        LabeledContent("上周利润", value: Money.yuan(last.profit))
                        LabeledContent("上周评分", value: String(format: "%.1f", last.rating.overall))
                        Text(last.rating.review)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("推进一周后，这里会显示客座率、利润和乘客短评。")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(18)
            }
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
