import SwiftUI

struct AchievementsView: View {
    @Environment(GameStore.self) private var store
    let onClose: () -> Void

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private var unlockedCount: Int {
        GameContent.achievements.filter { store.profile.unlockedAchievementIds.contains($0.id) }.count
    }

    var body: some View {
        ScreenScaffold(title: "Achievements", glyph: "rosette", onClose: onClose) {
            ScrollView {
                VStack(spacing: 14) {
                    InkPanel {
                        HStack {
                            Image(systemName: "rosette").font(.system(size: 24)).foregroundStyle(Theme.palette.torch)
                            Text("\(unlockedCount)/\(GameContent.achievements.count) unlocked")
                                .font(.heading(16)).foregroundStyle(Theme.palette.parchment)
                            Spacer()
                        }
                        .padding(16)
                    }
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(GameContent.achievements) { achievement in
                            AchievementCell(achievement: achievement,
                                            unlocked: store.profile.unlockedAchievementIds.contains(achievement.id),
                                            progress: store.profile.achievementProgress[achievement.id] ?? 0)
                        }
                    }
                }
                .padding(.horizontal, Metrics.pagePadding)
                .padding(.vertical, 16)
            }
            .scrollIndicators(.hidden)
        }
    }
}

struct AchievementCell: View {
    let achievement: AchievementDef
    let unlocked: Bool
    let progress: Int

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill((unlocked ? Theme.palette.torch : Theme.palette.mist).opacity(0.15)).frame(width: 56, height: 56)
                Image(systemName: unlocked ? achievement.glyph : "lock.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(unlocked ? Theme.palette.torch : Theme.palette.mist)
            }
            Text(achievement.name).font(.heading(14)).foregroundStyle(Theme.palette.parchment).multilineTextAlignment(.center).lineLimit(1)
            Text(achievement.detail).font(.body(11)).foregroundStyle(Theme.palette.mist).multilineTextAlignment(.center).lineLimit(2)
            if achievement.target > 1 && !unlocked {
                Text("\(min(progress, achievement.target))/\(achievement.target)")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.palette.torch)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 150)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(unlocked ? Theme.palette.torch.opacity(0.5) : Theme.palette.panelEdge, lineWidth: 1))
        )
        .opacity(unlocked ? 1 : 0.72)
    }
}
