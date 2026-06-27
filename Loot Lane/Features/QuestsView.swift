import SwiftUI

struct QuestsView: View {
    @Environment(GameStore.self) private var store
    let onClose: () -> Void

    var body: some View {
        ScreenScaffold(title: "Quests", glyph: "scroll.fill", onClose: onClose) {
            ScrollView {
                VStack(spacing: 12) {
                    headerCard
                    ForEach(GameContent.quests) { quest in
                        QuestRow(quest: quest,
                                 progress: progress(for: quest),
                                 claimed: store.profile.claimedQuestIds.contains(quest.id))
                    }
                }
                .padding(.horizontal, Metrics.pagePadding)
                .padding(.vertical, 16)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func progress(for quest: QuestDef) -> Int {
        store.profile.questProgress[quest.id] ?? 0
    }

    private var completedCount: Int {
        GameContent.quests.filter { store.profile.claimedQuestIds.contains($0.id) }.count
    }

    private var headerCard: some View {
        InkPanel {
            HStack {
                Image(systemName: "scroll.fill").font(.system(size: 24)).foregroundStyle(Theme.palette.torch)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(completedCount)/\(GameContent.quests.count) complete")
                        .font(.heading(16)).foregroundStyle(Theme.palette.parchment)
                    Text("Rewards are granted automatically.").font(.body(12)).foregroundStyle(Theme.palette.mist)
                }
                Spacer()
            }
            .padding(16)
        }
    }
}

struct QuestRow: View {
    let quest: QuestDef
    let progress: Int
    let claimed: Bool

    private var fraction: CGFloat {
        guard quest.target > 0 else { return 0 }
        return CGFloat(min(progress, quest.target)) / CGFloat(quest.target)
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.palette.torch.opacity(0.15)).frame(width: 48, height: 48)
                Image(systemName: claimed ? "checkmark.seal.fill" : quest.glyph)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(claimed ? Color(hex: "7ED957") : Theme.palette.torch)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(quest.name).font(.heading(15)).foregroundStyle(Theme.palette.parchment)
                Text(quest.detail).font(.body(11)).foregroundStyle(Theme.palette.mist).lineLimit(2)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.palette.ink.opacity(0.6))
                        Capsule().fill(claimed ? Color(hex: "7ED957") : Theme.palette.torch)
                            .frame(width: geo.size.width * fraction)
                    }
                }
                .frame(height: 6)
                Text("\(min(progress, quest.target))/\(quest.target)")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.palette.mist)
            }
            VStack(spacing: 2) {
                Image(systemName: "flame.circle.fill").foregroundStyle(Theme.palette.arcane)
                Text("\(quest.soulReward)").font(.numeric(14)).foregroundStyle(Theme.palette.parchment)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(claimed ? Color(hex: "7ED957").opacity(0.4) : Theme.palette.panelEdge, lineWidth: 1))
        )
    }
}
