import SwiftUI

struct StatsView: View {
    @Environment(GameStore.self) private var store
    let onClose: () -> Void

    private var stats: LifetimeStats { store.profile.stats }

    var body: some View {
        ScreenScaffold(title: "Statistics", glyph: "chart.bar.fill", onClose: onClose) {
            ScrollView {
                VStack(spacing: 16) {
                    overviewGrid
                    winRateCard
                    buildChart
                    detailList
                }
                .padding(.horizontal, Metrics.pagePadding)
                .padding(.vertical, 16)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var overviewGrid: some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: columns, spacing: 12) {
            statTile("Runs", "\(stats.runs)", "arrow.clockwise")
            statTile("Wins", "\(stats.wins)", "crown.fill")
            statTile("Best Floor", "\(stats.bestFloor)", "arrow.down.to.line")
            statTile("Best Depth", "\(stats.bestDepth)", "stairs")
            statTile("Kills", "\(stats.enemiesSlain)", "burst.fill")
            statTile("Bosses", "\(stats.bossesSlain)", "skull.fill")
            statTile("Relics", "\(stats.relicsFound)", "circle.hexagongrid.fill")
            statTile("Gold", "\(stats.goldEarned)", "dollarsign.circle.fill")
            statTile("Souls", "\(stats.soulsEarned)", "flame.circle.fill")
        }
    }

    private func statTile(_ label: String, _ value: String, _ glyph: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: glyph).font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.palette.torch)
            Text(value).font(.numeric(19)).foregroundStyle(Theme.palette.parchment).lineLimit(1).minimumScaleFactor(0.5)
            Text(label.uppercased()).font(.system(size: 9, weight: .heavy, design: .rounded)).tracking(0.5).foregroundStyle(Theme.palette.mist)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.palette.panel)
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.palette.panelEdge, lineWidth: 1)))
    }

    private var winRateCard: some View {
        let total = max(1, stats.wins + stats.deaths)
        let winFraction = Double(stats.wins) / Double(total)
        return InkPanel {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader("Win Rate", glyph: "chart.pie.fill")
                HStack(spacing: 16) {
                    ZStack {
                        Circle().stroke(Theme.palette.ember.opacity(0.4), lineWidth: 12).frame(width: 84, height: 84)
                        Circle().trim(from: 0, to: winFraction)
                            .stroke(Theme.palette.torch, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .frame(width: 84, height: 84)
                        Text("\(Int(winFraction * 100))%").font(.numeric(18)).foregroundStyle(Theme.palette.parchment)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        legendRow("Victories", "\(stats.wins)", Theme.palette.torch)
                        legendRow("Defeats", "\(stats.deaths)", Theme.palette.ember)
                        legendRow("Time Played", timeString, Theme.palette.mist)
                    }
                    Spacer()
                }
            }
            .padding(16)
        }
    }

    private var timeString: String {
        let minutes = Int(stats.timePlayed / 60)
        if minutes < 60 { return "\(minutes)m" }
        return "\(minutes / 60)h \(minutes % 60)m"
    }

    private func legendRow(_ label: String, _ value: String, _ tint: Color) -> some View {
        HStack(spacing: 8) {
            Circle().fill(tint).frame(width: 8, height: 8)
            Text(label).font(.body(13)).foregroundStyle(Theme.palette.mist)
            Spacer(minLength: 12)
            Text(value).font(.numeric(14)).foregroundStyle(Theme.palette.parchment)
        }
    }

    private var buildChart: some View {
        let counts = stats.buildTagCounts
        let sorted = counts.sorted { $0.value > $1.value }.prefix(6)
        let maxValue = sorted.map { $0.value }.max() ?? 1
        return InkPanel {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader("Favorite Builds", glyph: "circle.hexagongrid.fill")
                if sorted.isEmpty {
                    Text("Finish runs to chart your builds.").font(.body(13)).foregroundStyle(Theme.palette.mist).padding(.vertical, 8)
                } else {
                    ForEach(Array(sorted), id: \.key) { entry in
                        HStack(spacing: 10) {
                            Text(entry.key.capitalized).font(.heading(12)).foregroundStyle(Theme.palette.parchment).frame(width: 76, alignment: .leading)
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Theme.palette.ink.opacity(0.5))
                                    Capsule().fill(LinearGradient(colors: [Theme.palette.torch, Theme.palette.ember], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: max(8, geo.size.width * CGFloat(entry.value) / CGFloat(maxValue)))
                                }
                            }
                            .frame(height: 16)
                            Text("\(entry.value)").font(.numeric(13)).foregroundStyle(Theme.palette.mist).frame(width: 26)
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private var detailList: some View {
        InkPanel {
            VStack(spacing: 0) {
                detailRow("Favorite Build", stats.favoriteBuildTag.capitalized)
                Divider().overlay(Theme.palette.panelEdge)
                detailRow("Elites Slain", "\(stats.elitesSlain)")
                Divider().overlay(Theme.palette.panelEdge)
                detailRow("Average per Run", stats.runs > 0 ? "\(stats.enemiesSlain / max(1, stats.runs)) kills" : "—")
            }
            .padding(16)
        }
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.body(14)).foregroundStyle(Theme.palette.mist)
            Spacer()
            Text(value).font(.heading(14)).foregroundStyle(Theme.palette.parchment)
        }
        .padding(.vertical, 10)
    }
}
