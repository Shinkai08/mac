import SwiftUI

enum MainPane: String, CaseIterable, Identifiable {
    case map = "航线地图"
    case fleet = "机队座舱"
    case ratings = "乘客评分"
    case report = "周报"

    var id: String { rawValue }
}

struct MainView: View {
    @EnvironmentObject private var store: GameStore
    @State private var pane: MainPane = .map
    @State private var showOpenRoute = false

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            VStack(spacing: 0) {
                header
                Divider()
                detail
            }
        }
        .sheet(isPresented: $showOpenRoute) {
            OpenRouteView()
                .environmentObject(store)
                .frame(minWidth: 520, minHeight: 560)
        }
    }

    private var state: GameState {
        store.state!
    }

    private var sidebar: some View {
        List(selection: $pane) {
            Section("经营") {
                ForEach(MainPane.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            Section("已开航线") {
                if state.routes.isEmpty {
                    Text("还没有航线").foregroundStyle(.secondary)
                }
                ForEach(state.routes) { route in
                    Button {
                        store.selectedRouteId = route.id
                        pane = .map
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(Catalog.airport(state.hubId).name) → \(Catalog.airport(route.destinationId).name)")
                            Text("每周 \(route.weeklyFlights) 班 · 经济舱 \(Money.yuan(route.economyFare))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationSplitViewColumnWidth(min: 220, ideal: 250)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(state.airlineName).font(.title2.weight(.semibold))
                Text("第 \(state.week) 周 · 总部 \(Catalog.airport(state.hubId).name)")
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 22) {
                metric("现金", Money.yuan(state.cash))
                metric("声望", String(format: "%.1f", state.reputation))
                metric("综合评分", latestRating)
            }
            HStack(spacing: 10) {
                Button("开航线") { showOpenRoute = true }
                    .accessibilityLabel("开航线")
                Button("推进一周") { store.advanceWeek() }
                    .buttonStyle(.borderedProminent)
                    .disabled(state.bankrupt)
                    .accessibilityLabel("推进一周")
                    .keyboardShortcut(.return, modifiers: [.command])
                Button("推进 4 周") { store.advance(weeks: 4) }
                    .disabled(state.bankrupt)
                    .accessibilityLabel("推进 4 周")
                Menu("公司") {
                    Button("紧急贷款 20 万") { store.takeLoan() }
                        .disabled(state.loanUsed)
                    Divider()
                    Button("放弃本局并重开", role: .destructive) { store.reset() }
                }
                Spacer()
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private var detail: some View {
        if state.bankrupt {
            VStack(spacing: 12) {
                Text("公司已破产").font(.largeTitle.weight(.semibold))
                Text("现金连续两周无法恢复。可以重开一局，重新从 50 万和一架短程飞机开始。")
                    .foregroundStyle(.secondary)
                Button("重新开局") { store.reset() }
                    .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            switch pane {
            case .map:
                MapPane()
            case .fleet:
                FleetPane()
            case .ratings:
                RatingsPane()
            case .report:
                ReportPane()
            }
        }
    }

    private var latestRating: String {
        if let value = state.ratingHistory.last?.overall {
            return String(format: "%.1f", value)
        }
        return "暂无"
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.headline)
        }
    }
}
