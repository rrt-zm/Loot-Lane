import SwiftUI

struct LoadoutView: View {
    @Environment(GameStore.self) private var store
    @State private var selectedClassId: String = "c_knight"
    @State private var difficulty: GameDifficulty = .veteran
    @State private var challengeIds: Set<String> = []

    var body: some View {
        VStack(spacing: 0) {
            navBar
            ScrollView {
                VStack(spacing: 20) {
                    classSection
                    detailCard
                    difficultySection
                    challengeSection
                }
                .padding(.horizontal, Metrics.pagePadding)
                .padding(.vertical, 18)
            }
            .scrollIndicators(.hidden)
            startBar
        }
        .onAppear {
            if let first = store.claimableUnlockedClasses().first { selectedClassId = first.id }
        }
    }

    private var navBar: some View {
        HStack {
            Button {
                store.feedback.tap()
                store.backToHub()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.palette.parchment)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Theme.palette.panel))
            }
            Spacer()
            Text("PREPARE TO DESCEND")
                .font(.heading(15))
                .tracking(2)
                .foregroundStyle(Theme.palette.parchment)
            Spacer()
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, Metrics.pagePadding)
        .padding(.top, 14)
        .padding(.bottom, 8)
    }

    private var selectedClass: ClassDef {
        GameContent.classDef(selectedClassId) ?? GameContent.classes[0]
    }

    private var classSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Choose a Class", glyph: "person.fill")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(GameContent.classes) { cls in
                        let unlocked = store.profile.isClassUnlocked(cls.id)
                        Button {
                            guard unlocked else {
                                store.feedback.warning()
                                store.toast("Unlock in Hub Upgrades.", glyph: "lock.fill", tone: .bad)
                                return
                            }
                            store.feedback.tap()
                            selectedClassId = cls.id
                        } label: {
                            ClassSelectCard(cls: cls, unlocked: unlocked, selected: cls.id == selectedClassId)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var detailCard: some View {
        let cls = selectedClass
        let accent = Color(hex: cls.accentHex)
        return OrnateCard(accent: accent) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    GlyphMedallion(glyph: cls.glyph, tint: accent, size: 56)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(cls.name).font(.display(22)).foregroundStyle(Theme.palette.parchment)
                        Text(cls.flavor).font(.body(13)).foregroundStyle(Theme.palette.mist).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Divider().overlay(Theme.palette.panelEdge)
                HStack(spacing: 10) {
                    statPill("HP", "\(cls.baseStats.maxHealth)", "heart.fill", Color(hex: "E0563B"))
                    statPill("ATK", "\(cls.baseStats.attack)", "burst.fill", Color(hex: "F2B33D"))
                    statPill("ARM", "\(cls.baseStats.armor)", "shield.fill", Color(hex: "6BC6E8"))
                    statPill("SPD", "\(cls.baseStats.speed)", "hare.fill", Color(hex: "7ED957"))
                }
                startingKit(cls)
            }
            .padding(18)
        }
    }

    private func statPill(_ label: String, _ value: String, _ glyph: String, _ tint: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: glyph).font(.system(size: 13, weight: .bold)).foregroundStyle(tint)
            Text(value).font(.numeric(17)).foregroundStyle(Theme.palette.parchment)
            Text(label).font(.system(size: 9, weight: .bold, design: .rounded)).foregroundStyle(Theme.palette.mist)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 12).fill(Theme.palette.ink.opacity(0.4)))
    }

    private func startingKit(_ cls: ClassDef) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("STARTING KIT").font(.system(size: 10, weight: .heavy)).tracking(1.5).foregroundStyle(Theme.palette.mist)
            if let weapon = GameContent.weapon(cls.startingWeaponId) {
                kitRow(glyph: "scope", title: weapon.name, tint: Theme.schoolColor(weapon.school), rarity: weapon.rarity)
            }
            ForEach(cls.startingRelicIds, id: \.self) { id in
                if let relic = GameContent.relic(id) {
                    kitRow(glyph: "circle.hexagongrid.fill", title: relic.name, tint: Theme.rarityColor(relic.rarity), rarity: relic.rarity)
                }
            }
            ForEach(cls.startingSkillIds, id: \.self) { id in
                if let skill = GameContent.skill(id) {
                    kitRow(glyph: "sparkles", title: skill.name, tint: Theme.schoolColor(skill.school), rarity: nil)
                }
            }
        }
    }

    private func kitRow(glyph: String, title: String, tint: Color, rarity: Rarity?) -> some View {
        HStack(spacing: 10) {
            Image(systemName: glyph).font(.system(size: 13, weight: .bold)).foregroundStyle(tint).frame(width: 20)
            Text(title).font(.heading(13)).foregroundStyle(Theme.palette.parchment)
            Spacer()
            if let rarity { RarityBadge(rarity: rarity) }
        }
    }

    private var difficultySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Difficulty", glyph: "flame.fill")
            HStack(spacing: 10) {
                ForEach(GameDifficulty.allCases, id: \.self) { diff in
                    Button {
                        store.feedback.tap()
                        difficulty = diff
                    } label: {
                        VStack(spacing: 4) {
                            Text(diff.title).font(.heading(14))
                            Text("×\(String(format: "%.1f", diff.soulBonus)) souls").font(.system(size: 10, weight: .bold, design: .rounded))
                        }
                        .foregroundStyle(difficulty == diff ? Theme.palette.ink : Theme.palette.parchment)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(difficulty == diff ? Theme.palette.torch : Theme.palette.panel)
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.palette.panelEdge, lineWidth: 1))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var challengeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("Challenge Modifiers", glyph: "bolt.shield.fill", accent: Theme.palette.ember)
            Text("Optional. Greater risk, greater souls.")
                .font(.body(12)).foregroundStyle(Theme.palette.mist)
            ForEach(ChallengeContent.all) { mod in
                let active = challengeIds.contains(mod.id)
                Button {
                    store.feedback.tap()
                    if active { challengeIds.remove(mod.id) } else { challengeIds.insert(mod.id) }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: mod.glyph)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(active ? Theme.palette.ember : Theme.palette.mist)
                            .frame(width: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(mod.name).font(.heading(14)).foregroundStyle(Theme.palette.parchment)
                            Text(mod.detail).font(.body(12)).foregroundStyle(Theme.palette.mist)
                        }
                        Spacer()
                        Image(systemName: active ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(active ? Theme.palette.ember : Theme.palette.panelEdge)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Theme.palette.panel)
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(active ? Theme.palette.ember.opacity(0.6) : Theme.palette.panelEdge, lineWidth: 1))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var startBar: some View {
        VStack {
            Button {
                store.feedback.success()
                store.startRun(classId: selectedClassId, difficulty: difficulty, isDaily: false, challengeIds: Array(challengeIds))
            } label: {
                Label("Enter the Lane", systemImage: "arrow.down.forward.circle.fill")
            }
            .buttonStyle(RuneButtonStyle(fill: Theme.palette.ember))
        }
        .padding(.horizontal, Metrics.pagePadding)
        .padding(.top, 10)
        .padding(.bottom, 24)
        .background(
            Theme.palette.abyss.opacity(0.7)
                .blur(radius: 8)
                .ignoresSafeArea()
        )
    }
}

struct ClassSelectCard: View {
    let cls: ClassDef
    let unlocked: Bool
    let selected: Bool

    var body: some View {
        let accent = Color(hex: cls.accentHex)
        VStack(spacing: 8) {
            GlyphMedallion(glyph: unlocked ? cls.glyph : "lock.fill", tint: unlocked ? accent : Theme.palette.mist, size: 50)
            Text(unlocked ? cls.name : "Locked")
                .font(.heading(12))
                .foregroundStyle(Theme.palette.parchment)
                .lineLimit(1)
            Text(unlocked ? cls.signatureSchool.title : "\(cls.unlockCost) souls")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(unlocked ? Theme.schoolColor(cls.signatureSchool) : Theme.palette.arcane)
        }
        .frame(width: 104, height: 124)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(selected ? accent.opacity(0.18) : Theme.palette.dusk)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(selected ? accent : Theme.palette.panelEdge, lineWidth: selected ? 2 : 1))
        )
    }
}
