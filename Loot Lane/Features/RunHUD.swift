import SwiftUI

struct RunHUD: View {
    @Environment(GameStore.self) private var store
    let run: RunState

    private var profile: HeroProfile { CombatResolver.foldedProfile(for: run) }

    var body: some View {
        InkPanel {
            VStack(spacing: 10) {
                healthRow
                statsRow
                loadoutRow
                if !run.potionIds.isEmpty || !run.skillIds.isEmpty {
                    potionSkillRow
                }
            }
            .padding(12)
        }
    }

    private var healthRow: some View {
        let maxH = profile.maxHealth
        return HStack(spacing: 10) {
            StatBar(value: run.currentHealth, maxValue: maxH, tint: Color(hex: "E0563B"),
                    trackTint: Theme.palette.ink.opacity(0.6), glyph: "heart.fill")
            levelBadge
        }
    }

    private var levelBadge: some View {
        VStack(spacing: 2) {
            Text("LV \(run.level)")
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.palette.torch)
            Capsule()
                .fill(Theme.palette.ink.opacity(0.6))
                .frame(width: 44, height: 5)
                .overlay(alignment: .leading) {
                    Capsule().fill(Theme.palette.arcane)
                        .frame(width: 44 * xpFraction, height: 5)
                }
        }
    }

    private var xpFraction: CGFloat {
        guard run.xpToNext > 0 else { return 0 }
        return CGFloat(run.xp) / CGFloat(run.xpToNext)
    }

    private var statsRow: some View {
        HStack(spacing: 8) {
            miniStat("burst.fill", "\(profile.attack)", Color(hex: "F2B33D"))
            miniStat("shield.fill", "\(profile.armor)", Color(hex: "6BC6E8"))
            miniStat("hare.fill", "\(profile.speed)", Color(hex: "7ED957"))
            miniStat("scope", "\(Int(profile.critChance * 100))%", Color(hex: "E0563B"))
            Spacer()
            ForEach(0..<max(run.maxRestCharges, 1), id: \.self) { i in
                Image(systemName: i < run.restCharges ? "moon.fill" : "moon")
                    .font(.system(size: 12))
                    .foregroundStyle(i < run.restCharges ? Theme.palette.mist : Theme.palette.panelEdge)
            }
        }
    }

    private func miniStat(_ glyph: String, _ value: String, _ tint: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: glyph).font(.system(size: 11, weight: .bold)).foregroundStyle(tint)
            Text(value).font(.numeric(13)).foregroundStyle(Theme.palette.parchment)
        }
    }

    private var loadoutRow: some View {
        HStack(spacing: 8) {
            if let weapon = GameContent.weapon(run.equippedWeaponId) {
                HStack(spacing: 5) {
                    Image(systemName: "scope").font(.system(size: 11, weight: .bold))
                    Text(weapon.name).font(.system(size: 11, weight: .bold, design: .rounded)).lineLimit(1)
                }
                .foregroundStyle(Theme.schoolColor(weapon.school))
                .padding(.horizontal, 9).padding(.vertical, 6)
                .background(Capsule().fill(Theme.palette.ink.opacity(0.5)))
            }
            Spacer()
            HStack(spacing: 5) {
                ForEach(Array(run.relicIds.enumerated()), id: \.offset) { index, id in
                    if let relic = GameContent.relic(id) {
                        Image(systemName: "circle.hexagongrid.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(Theme.rarityColor(relic.rarity))
                            .contextMenu {
                                Button(role: .destructive) { store.dropRelic(at: index) } label: {
                                    Label("Discard \(relic.name)", systemImage: "trash")
                                }
                            }
                    }
                }
                ForEach(0..<max(0, run.relicSlots - run.relicIds.count), id: \.self) { _ in
                    Image(systemName: "circle.dotted")
                        .font(.system(size: 16))
                        .foregroundStyle(Theme.palette.panelEdge)
                }
            }
        }
    }

    private var potionSkillRow: some View {
        HStack(spacing: 8) {
            ForEach(Array(run.potionIds.enumerated()), id: \.offset) { index, id in
                if let potion = GameContent.potion(id) {
                    Button {
                        store.usePotion(at: index)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: potion.kind.glyph).font(.system(size: 12, weight: .bold))
                            Text(potion.name).font(.system(size: 10, weight: .bold, design: .rounded)).lineLimit(1)
                        }
                        .foregroundStyle(Theme.rarityColor(potion.rarity))
                        .padding(.horizontal, 9).padding(.vertical, 6)
                        .background(Capsule().fill(Theme.palette.ink.opacity(0.5))
                            .overlay(Capsule().stroke(Theme.rarityColor(potion.rarity).opacity(0.5), lineWidth: 1)))
                    }
                    .buttonStyle(.plain)
                }
            }
            Spacer()
            if !run.skillIds.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "sparkles").font(.system(size: 11, weight: .bold))
                    Text("\(run.skillIds.count) skills").font(.system(size: 11, weight: .bold, design: .rounded))
                }
                .foregroundStyle(Theme.palette.arcane)
            }
        }
    }
}
