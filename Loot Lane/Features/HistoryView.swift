import SwiftUI

struct HistoryView: View {
    @Environment(GameStore.self) private var store
    let onClose: () -> Void

    var body: some View {
        ScreenScaffold(title: "Run History", glyph: "clock.arrow.circlepath", onClose: onClose) {
            if store.history.isEmpty {
                EmptyStateView(glyph: "clock.arrow.circlepath", title: "No Runs Yet",
                               message: "Your past descents will be chronicled here once you brave the lane.")
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(store.history) { record in
                            HistoryRow(record: record)
                        }
                    }
                    .padding(.horizontal, Metrics.pagePadding)
                    .padding(.vertical, 16)
                }
                .scrollIndicators(.hidden)
            }
        }
    }
}

struct HistoryRow: View {
    let record: RunRecord

    private var accent: Color {
        switch record.outcome {
        case .victorious: return Theme.palette.torch
        case .died: return Theme.palette.ember
        case .abandoned: return Theme.palette.mist
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(accent.opacity(0.16)).frame(width: 46, height: 46)
                Image(systemName: record.outcome == .victorious ? "crown.fill" : (record.outcome == .died ? "skull.fill" : "flag.slash.fill"))
                    .font(.system(size: 18, weight: .bold)).foregroundStyle(accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(record.className).font(.heading(14)).foregroundStyle(Theme.palette.parchment)
                    if record.isDaily { Image(systemName: "calendar").font(.system(size: 10)).foregroundStyle(Theme.palette.arcane) }
                }
                Text("Floor \(record.floorReached) · \(record.kills) kills · \(record.buildTag.capitalized)")
                    .font(.body(11)).foregroundStyle(Theme.palette.mist)
                Text(record.outcome.title + " · " + record.difficulty.title)
                    .font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(accent)
            }
            Spacer(minLength: 0)
            VStack(spacing: 2) {
                Image(systemName: "flame.circle.fill").font(.system(size: 14)).foregroundStyle(Theme.palette.arcane)
                Text("\(record.soulsEarned)").font(.numeric(14)).foregroundStyle(Theme.palette.parchment)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.palette.panelEdge, lineWidth: 1))
        )
    }
}
