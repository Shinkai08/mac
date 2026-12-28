import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        Group {
            if store.state == nil {
                NewGameView()
            } else {
                MainView()
            }
        }
        .alert("云翼航空", isPresented: Binding(
            get: { store.alertText != nil },
            set: { if !$0 { store.alertText = nil } }
        )) {
            Button("知道了", role: .cancel) { store.alertText = nil }
        } message: {
            Text(store.alertText ?? "")
        }
    }
}

struct NewGameView: View {
    @EnvironmentObject private var store: GameStore
    @State private var name = "云翼航空"
    @State private var hubId = "sha"

    private var hubs: [Airport] {
        Catalog.airports.filter(\.hubEligible)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("云翼航空")
                .font(.largeTitle.weight(.semibold))
            Text("从一架短程飞机和 50 万现金开始，经营自己的航空公司。")
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                Text("航司名称")
                    .font(.headline)
                TextField("航司名称", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 320)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("总部城市")
                    .font(.headline)
                Picker("总部城市", selection: $hubId) {
                    ForEach(hubs) { airport in
                        Text("\(airport.name) \(airport.code)").tag(airport.id)
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: 240, alignment: .leading)
            }

            HStack(spacing: 24) {
                labeled("开局现金", "50 万")
                labeled("开局飞机", "云雀 YQ-70")
                labeled("最大航程", "约 1,300 公里")
            }

            Button("开始经营") {
                store.start(name: name, hubId: hubId)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityLabel("开始经营")

            Spacer()
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private func labeled(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title3.weight(.medium))
        }
    }
}
