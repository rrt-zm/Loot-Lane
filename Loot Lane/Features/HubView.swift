import SwiftUI

enum HubDestination: String, Identifiable {
    case upgrades
    case codex
    case quests
    case achievements
    case stats
    case history
    case settings
    var id: String { rawValue }
}

struct HubView: View {
    @Environment(GameStore.self) private var store
    @State private var destination: HubDestination?
    @State private var glow = false

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                header
                if store.run != nil { resumeBanner }
                heroShowcase
                startButtons
                navGrid
                footer
            }
            .padding(.horizontal, Metrics.pagePadding)
            .padding(.top, 18)
            .padding(.bottom, 40)
        }
        .scrollIndicators(.hidden)
        .fullScreenCover(item: $destination) { dest in
            destinationView(dest)
                .environment(store)
        }
        .onAppear { glow = true }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("LOOT LANE")
                    .font(.display(30))
                    .foregroundStyle(Theme.palette.parchment)
                    .tracking(2)
                Text("Pocket Roguelike")
                    .font(.heading(13))
                    .tracking(2)
                    .foregroundStyle(Theme.palette.mist)
            }
            Spacer()
            soulsBadge
        }
    }

    private var soulsBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: "flame.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(Theme.palette.arcane)
                .shadow(color: Theme.palette.arcane.opacity(glow ? 0.8 : 0.3), radius: glow ? 10 : 3)
                .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: glow)
            Text("\(store.profile.souls)")
                .font(.numeric(22))
                .foregroundStyle(Theme.palette.parchment)
            Text("souls")
                .font(.heading(12))
                .foregroundStyle(Theme.palette.mist)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(
            Capsule().fill(Theme.palette.panel)
                .overlay(Capsule().stroke(Theme.palette.arcane.opacity(0.5), lineWidth: 1))
        )
    }

    private var resumeBanner: some View {
        Button {
            store.feedback.tap()
            store.resumeRun()
        } label: {
            HStack(spacing: 14) {
                GlyphMedallion(glyph: "play.fill", tint: Theme.palette.torch, size: 44)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Resume Descent")
                        .font(.heading(17))
                        .foregroundStyle(Theme.palette.parchment)
                    if let run = store.run {
                        Text("Floor \(run.floorIndex) · \(GameContent.floor(run.floorIndex).name)")
                            .font(.body(13))
                            .foregroundStyle(Theme.palette.mist)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Theme.palette.torch)
            }
            .padding(16)
            .background(
                OrnateCard(accent: Theme.palette.torch) { Color.clear }
            )
        }
        .buttonStyle(.plain)
    }

    private var heroShowcase: some View {
        let classes = GameContent.classes
        let unlockedCount = classes.filter { store.profile.isClassUnlocked($0.id) }.count
        return InkPanel {
            VStack(spacing: 14) {
                HStack {
                    SectionHeader("Your Roster", glyph: "person.3.fill")
                    Spacer()
                    Text("\(unlockedCount)/\(classes.count)")
                        .font(.numeric(15))
                        .foregroundStyle(Theme.palette.mist)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(classes) { cls in
                            ClassMiniCard(cls: cls, unlocked: store.profile.isClassUnlocked(cls.id))
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private var startButtons: some View {
        VStack(spacing: 12) {
            Button {
                store.feedback.tap()
                store.beginLoadout()
            } label: {
                Label("Begin a Run", systemImage: "arrow.down.forward.circle.fill")
            }
            .buttonStyle(RuneButtonStyle(fill: Theme.palette.ember))

            Button {
                store.feedback.tap()
                store.startRun(classId: defaultClassId, difficulty: .veteran, isDaily: true, challengeIds: [])
            } label: {
                HStack {
                    Image(systemName: "calendar")
                    Text(store.dailyAvailable ? "Daily Run" : "Daily Run · Complete")
                    Spacer()
                    Text(MetaService.todayKey())
                        .font(.numeric(13))
                        .foregroundStyle(Theme.palette.mist)
                }
            }
            .buttonStyle(RuneButtonStyle(fill: Theme.palette.arcane, prominent: store.dailyAvailable))
            .disabled(!store.dailyAvailable)
            .opacity(store.dailyAvailable ? 1 : 0.6)
        }
    }

    private var defaultClassId: String {
        store.claimableUnlockedClasses().first?.id ?? "c_knight"
    }

    private var navGrid: some View {
        let items: [(HubDestination, String, String)] = [
            (.upgrades, "Hub Upgrades", "hammer.fill"),
            (.codex, "Codex", "book.fill"),
            (.quests, "Quests", "scroll.fill"),
            (.achievements, "Achievements", "rosette"),
            (.stats, "Statistics", "chart.bar.fill"),
            (.history, "Run History", "clock.arrow.circlepath")
        ]
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(items, id: \.0) { item in
                HubTile(title: item.1, glyph: item.2) {
                    store.feedback.tap()
                    destination = item.0
                }
            }
        }
    }

    private var footer: some View {
        Button {
            store.feedback.tap()
            destination = .settings
        } label: {
            Label("Settings", systemImage: "gearshape.fill")
                .font(.heading(15))
                .foregroundStyle(Theme.palette.mist)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Theme.palette.panelEdge, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func destinationView(_ dest: HubDestination) -> some View {
        switch dest {
        case .upgrades: UpgradesView { destination = nil }
        case .codex: CodexView { destination = nil }
        case .quests: QuestsView { destination = nil }
        case .achievements: AchievementsView { destination = nil }
        case .stats: StatsView { destination = nil }
        case .history: HistoryView { destination = nil }
        case .settings: SettingsView { destination = nil }
        }
    }
}

struct ClassMiniCard: View {
    let cls: ClassDef
    let unlocked: Bool

    var body: some View {
        VStack(spacing: 8) {
            GlyphMedallion(glyph: unlocked ? cls.glyph : "lock.fill", tint: unlocked ? Color(hex: cls.accentHex) : Theme.palette.mist, size: 54)
            Text(unlocked ? cls.name : "Locked")
                .font(.heading(12))
                .foregroundStyle(unlocked ? Theme.palette.parchment : Theme.palette.mist)
                .lineLimit(1)
            if !unlocked {
                Text("\(cls.unlockCost) souls")
                    .font(.numeric(11))
                    .foregroundStyle(Theme.palette.arcane)
            } else {
                Text(cls.signatureSchool.title)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.schoolColor(cls.signatureSchool))
            }
        }
        .frame(width: 96, height: 116)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.palette.dusk)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(unlocked ? Color(hex: cls.accentHex).opacity(0.5) : Theme.palette.panelEdge, lineWidth: 1))
        )
    }
}

struct HubTile: View {
    let title: String
    let glyph: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: glyph)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Theme.palette.torch)
                Text(title)
                    .font(.heading(14))
                    .foregroundStyle(Theme.palette.parchment)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 96)
            .background(
                RoundedRectangle(cornerRadius: Metrics.panelCorner, style: .continuous)
                    .fill(Theme.palette.panel)
                    .overlay(RoundedRectangle(cornerRadius: Metrics.panelCorner, style: .continuous).stroke(Theme.palette.panelEdge, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
        .pressableScale()
    }
}
