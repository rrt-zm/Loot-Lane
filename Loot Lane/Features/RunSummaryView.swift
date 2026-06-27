import SwiftUI

struct RunSummaryView: View {
    @Environment(GameStore.self) private var store
    @State private var revealSouls = false
    @State private var soulCount = 0

    var body: some View {
        if let summary = store.summary {
            content(summary)
        } else {
            Color.clear.onAppear { store.finishSummary() }
        }
    }

    private func content(_ summary: RunSummary) -> some View {
        let victorious = summary.outcome == .victorious
        let accent = victorious ? Theme.palette.torch : Theme.palette.ember
        return VStack(spacing: 0) {
            Spacer()
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [accent.opacity(0.45), .clear], center: .center, startRadius: 6, endRadius: 150))
                    .frame(width: 260, height: 260)
                Image(systemName: victorious ? "crown.fill" : "skull.fill")
                    .font(.system(size: 84, weight: .bold))
                    .foregroundStyle(accent)
            }
            Text(summary.outcome.title)
                .font(.display(34))
                .foregroundStyle(Theme.palette.parchment)
            Text(summary.causeOfDeath.isEmpty ? "A run for the ages." : summary.causeOfDeath)
                .font(.body(14))
                .foregroundStyle(Theme.palette.mist)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
                .padding(.top, 4)

            soulReward(summary, accent: accent)

            statsGrid(summary)
                .padding(.horizontal, 20)
                .padding(.top, 16)

            Spacer()

            VStack(spacing: 10) {
                Button {
                    store.feedback.tap()
                    store.finishSummary()
                    store.beginLoadout()
                } label: {
                    Label("Descend Again", systemImage: "arrow.clockwise")
                }
                .buttonStyle(RuneButtonStyle(fill: accent, textColor: Theme.palette.ink))

                Button {
                    store.feedback.tap()
                    store.finishSummary()
                } label: {
                    Text("Return to Hub")
                }
                .buttonStyle(RuneButtonStyle(fill: Theme.palette.panel, textColor: Theme.palette.parchment, prominent: false))
            }
            .padding(.horizontal, Metrics.pagePadding)
            .padding(.bottom, 28)
        }
        .onAppear { animateSouls(to: summary.soulsEarned) }
    }

    private func soulReward(_ summary: RunSummary, accent: Color) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 10) {
                Image(systemName: "flame.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(Theme.palette.arcane)
                    .scaleEffect(revealSouls ? 1 : 0.5)
                Text("\(soulCount)")
                    .font(.numeric(34))
                    .foregroundStyle(Theme.palette.parchment)
                    .contentTransition(.numericText())
                Text("souls").font(.heading(15)).foregroundStyle(Theme.palette.mist)
            }
            if summary.questSouls > 0 {
                Text("+\(summary.questSouls) from completed quests")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "7ED957"))
            }
        }
        .padding(.top, 16)
    }

    private func statsGrid(_ summary: RunSummary) -> some View {
        InkPanel {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    summaryStat("Floor", "\(summary.floorReached)", "arrow.down.circle.fill")
                    summaryStat("Depth", "\(summary.depth)", "stairs")
                    summaryStat("Kills", "\(summary.kills)", "burst.fill")
                }
                HStack(spacing: 12) {
                    summaryStat("Gold", "\(summary.gold)", "dollarsign.circle.fill")
                    summaryStat("Build", summary.buildTag.capitalized, "circle.hexagongrid.fill")
                    summaryStat("Mode", summary.difficulty.title, "flame.fill")
                }
            }
            .padding(16)
        }
    }

    private func summaryStat(_ label: String, _ value: String, _ glyph: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: glyph).font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.palette.torch)
            Text(value).font(.numeric(17)).foregroundStyle(Theme.palette.parchment).lineLimit(1).minimumScaleFactor(0.6)
            Text(label.uppercased()).font(.system(size: 9, weight: .heavy, design: .rounded)).tracking(1).foregroundStyle(Theme.palette.mist)
        }
        .frame(maxWidth: .infinity)
    }

    private func animateSouls(to target: Int) {
        revealSouls = true
        guard store.animationsEnabled, target > 0 else { soulCount = target; return }
        let steps = min(target, 30)
        let increment = max(1, target / steps)
        Task {
            var current = 0
            while current < target {
                current = min(target, current + increment)
                withAnimation(.easeOut(duration: 0.06)) { soulCount = current }
                try? await Task.sleep(nanoseconds: 45_000_000)
            }
        }
    }
}
