import SwiftUI

struct FleetPane: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        let state = store.state!
        HSplitView {
            List(state.aircraft, selection: $store.selectedAircraftId) { plane in
                VStack(alignment: .leading, spacing: 3) {
                    Text(plane.name)
                    Text("\(Catalog.aircraftType(plane.typeId).name) · \(plane.layout.title)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(utilizationText(state, plane))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if plane.groundedWeeks > 0 {
                        Text("停场中，还剩 \(plane.groundedWeeks) 周")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
                .tag(plane.id)
            }
            .frame(minWidth: 240)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let plane = state.aircraft.first(where: { $0.id == store.selectedAircraftId }) ?? state.aircraft.first {
                        aircraftDetail(state, plane)
                    }
                    Divider()
                    leaseSection(state)
                    Divider()
                    serviceSection(state)
                }
                .padding(20)
            }
        }
    }

    private func aircraftDetail(_ state: GameState, _ plane: Aircraft) -> some View {
        let type = Catalog.aircraftType(plane.typeId)
        return VStack(alignment: .leading, spacing: 12) {
            Text(plane.name).font(.title3.weight(.semibold))
            Text("\(type.name) · 航程约 \(Int(type.rangeKm)) 公里 · \(plane.owned ? "自有" : "租赁")")
                .foregroundStyle(.secondary)
            Text("当前布局：\(plane.layout.title)，经济舱 \(plane.layout.economySeats(on: type)) 座，商务舱 \(plane.layout.businessSeats(on: type)) 座")
            Text(utilizationText(state, plane))
                .foregroundStyle(.secondary)
            Text("改装会立刻扣费，并停场 1 周。停场期间这架飞机不能执飞。")
                .foregroundStyle(.secondary)
            ForEach(CabinLayout.allCases) { layout in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(layout.title).font(.headline)
                        Text(layout.summary).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(Money.yuan(layout.refitCost(on: type)))
                    Button(plane.layout == layout ? "当前布局" : "改装") {
                        store.refit(aircraftId: plane.id, layout: layout)
                    }
                    .disabled(plane.layout == layout || plane.groundedWeeks > 0)
                }
                .padding(10)
                .background(Color(nsColor: .controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private func leaseSection(_ state: GameState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("租赁更大的飞机").font(.headline)
            Text("押金为两周租金。租来的飞机每周都要付租金。")
                .foregroundStyle(.secondary)
            ForEach(Catalog.aircraftTypes.filter { $0.id != Catalog.starterTypeId }) { type in
                HStack {
                    VStack(alignment: .leading) {
                        Text(type.name)
                        Text("约 \(type.seatsHint) 座 · 航程 \(Int(type.rangeKm)) 公里 · 每周 \(Int(type.weeklyHours)) 飞时 · 周租 \(Money.yuan(type.weeklyLease))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("租赁") { store.lease(typeId: type.id) }
                }
            }
        }
    }

    private func serviceSection(_ state: GameState) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("客舱服务").font(.headline)
            Picker("服务等级", selection: Binding(
                get: { state.service },
                set: { store.setService($0) }
            )) {
                ForEach(ServiceLevel.allCases) { level in
                    Text("\(level.title) · 每位旅客 \(Money.yuan(level.costPerPassenger))").tag(level)
                }
            }
            .pickerStyle(.radioGroup)
        }
    }

    private func utilizationText(_ state: GameState, _ plane: Aircraft) -> String {
        let type = Catalog.aircraftType(plane.typeId)
        let used = Simulation.hoursUsed(state: state, aircraftId: plane.id)
        return "本周飞时 \(Int(used.rounded())) / \(Int(type.weeklyHours)) 小时"
    }
}
