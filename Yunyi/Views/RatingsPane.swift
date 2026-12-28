import SwiftUI

struct RatingsPane: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        let state = store.state!
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("乘客评分").font(.title3.weight(.semibold))
                Text("评分按 10 分计。舒适主要看座椅布局，票价看是否接近市场价，准点看延误，服务看客舱档次。综合评分会影响下周客源。")
                    .foregroundStyle(.secondary)

                if let latest = state.ratingHistory.last {
                    HStack(spacing: 18) {
                        score("综合", latest.overall)
                        score("票价", latest.fare)
                        score("舒适", latest.comfort)
                        score("准点", latest.punctuality)
                        score("服务", latest.service)
                    }
                    Text(latest.review)
                        .font(.title3)
                } else {
                    Text("开通航线并推进一周后，这里会出现 NPC 乘客评分和短评。")
                        .foregroundStyle(.secondary)
                }

                if !state.ratingHistory.isEmpty {
                    Divider()
                    ForEach(Array(state.ratingHistory.reversed().enumerated()), id: \.offset) { _, rating in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("第 \(rating.week) 周 · 综合 \(String(format: "%.1f", rating.overall))")
                                .font(.headline)
                            Text(rating.review).foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func score(_ title: String, _ value: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(String(format: "%.1f", value)).font(.title2.weight(.semibold))
        }
    }
}

struct ReportPane: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        let state = store.state!
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("周报").font(.title3.weight(.semibold))
                if let report = state.lastReport {
                    if let event = report.eventText {
                        Text(event).foregroundStyle(.orange)
                    }
                    HStack(spacing: 24) {
                        metric("收入", Money.yuan(report.revenue))
                        metric("成本", Money.yuan(report.cost))
                        metric("利润", Money.yuan(report.profit))
                        metric("结算后现金", Money.yuan(report.cashAfter))
                    }
                    Text("本周燃油系数 \(String(format: "%.2f", report.fuelPrice))")
                        .foregroundStyle(.secondary)
                    ForEach(report.routes.sorted(by: { $0.profit < $1.profit })) { row in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(row.destinationName).font(.headline)
                            if row.flown {
                                Text("旅客 \(row.passengers) 人 · 客座率 \(String(format: "%.0f%%", row.loadFactor * 100)) · 份额 \(String(format: "%.0f%%", row.playerShare * 100)) · 利润 \(Money.yuan(row.profit)) · 评分 \(String(format: "%.1f", row.rating.overall))")
                                    .foregroundStyle(.secondary)
                                if !row.rivalText.isEmpty {
                                    Text(row.rivalText)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            } else {
                                Text(row.rivalText)
                                    .foregroundStyle(.orange)
                            }
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(nsColor: .controlBackgroundColor))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    if report.routes.isEmpty {
                        Text("本周没有航班执飞。可能还没开航线，或飞机正在停场。")
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("推进一周后，这里会列出收入、成本和各航线盈亏。亏损航线会排在前面。")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title3.weight(.medium))
        }
    }
}
