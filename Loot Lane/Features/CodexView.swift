import SwiftUI

private enum CodexTab: String, CaseIterable, Identifiable {
    case enemies = "Enemies"
    case weapons = "Weapons"
    case relics = "Relics"
    case potions = "Potions"
    case classes = "Classes"
    var id: String { rawValue }
}

struct CodexView: View {
    @Environment(GameStore.self) private var store
    let onClose: () -> Void
    @State private var tab: CodexTab = .enemies

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScreenScaffold(title: "Codex", glyph: "book.fill", onClose: onClose) {
            VStack(spacing: 12) {
                segmented
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        gridContent
                    }
                    .padding(.horizontal, Metrics.pagePadding)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
            }
        }
    }

    private var segmented: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CodexTab.allCases) { item in
                    Button {
                        store.feedback.tap()
                        tab = item
                    } label: {
                        Text(item.rawValue)
                            .font(.heading(13))
                            .foregroundStyle(tab == item ? Theme.palette.ink : Theme.palette.parchment)
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(Capsule().fill(tab == item ? Theme.palette.torch : Theme.palette.panel))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Metrics.pagePadding)
        }
    }

    @ViewBuilder
    private var gridContent: some View {
        switch tab {
        case .enemies:
            ForEach(GameContent.enemies) { enemy in
                let known = store.profile.discoveredEnemyIds.contains(enemy.id)
                CodexCell(glyph: enemy.glyph, title: enemy.name, subtitle: known ? enemy.archetype.title : "Undiscovered",
                          tint: Theme.schoolColor(enemy.school), known: known, detail: known ? enemy.flavor : nil,
                          footer: known ? "HP \(enemy.baseStats.maxHealth) · ATK \(enemy.baseStats.attack)" : nil)
            }
        case .weapons:
            ForEach(GameContent.weapons) { weapon in
                let known = store.profile.discoveredWeaponIds.contains(weapon.id)
                CodexCell(glyph: "scope", title: weapon.name, subtitle: known ? weapon.rarity.title : "Undiscovered",
                          tint: Theme.schoolColor(weapon.school), known: known, detail: known ? ItemSummary.modifierText(weapon.modifiers) : nil, footer: nil)
            }
        case .relics:
            ForEach(GameContent.relics) { relic in
                let known = store.profile.discoveredRelicIds.contains(relic.id)
                CodexCell(glyph: "circle.hexagongrid.fill", title: relic.name, subtitle: known ? relic.rarity.title : "Undiscovered",
                          tint: Theme.rarityColor(relic.rarity), known: known, detail: known ? ItemSummary.modifierText(relic.modifiers) : nil, footer: nil)
            }
        case .potions:
            ForEach(GameContent.potions) { potion in
                let known = store.profile.discoveredPotionIds.contains(potion.id)
                CodexCell(glyph: potion.kind.glyph, title: potion.name, subtitle: known ? potion.rarity.title : "Undiscovered",
                          tint: Theme.rarityColor(potion.rarity), known: known, detail: known ? ItemSummary.potionText(potion) : nil, footer: nil)
            }
        case .classes:
            ForEach(GameContent.classes) { cls in
                let known = store.profile.isClassUnlocked(cls.id)
                CodexCell(glyph: cls.glyph, title: cls.name, subtitle: known ? cls.signatureSchool.title : "Locked",
                          tint: Color(hex: cls.accentHex), known: known, detail: known ? cls.flavor : nil, footer: nil)
            }
        }
    }
}

struct CodexCell: View {
    let glyph: String
    let title: String
    let subtitle: String
    let tint: Color
    let known: Bool
    let detail: String?
    let footer: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle().fill((known ? tint : Theme.palette.mist).opacity(0.16)).frame(width: 42, height: 42)
                    Image(systemName: known ? glyph : "questionmark")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(known ? tint : Theme.palette.mist)
                }
                Spacer()
            }
            Text(known ? title : "???").font(.heading(14)).foregroundStyle(Theme.palette.parchment).lineLimit(1)
            Text(subtitle).font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(known ? tint : Theme.palette.mist)
            if let detail, known {
                Text(detail).font(.body(11)).foregroundStyle(Theme.palette.mist).lineLimit(3)
            }
            if let footer, known {
                Text(footer).font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(Theme.palette.torch)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(known ? tint.opacity(0.4) : Theme.palette.panelEdge, lineWidth: 1))
        )
        .opacity(known ? 1 : 0.7)
    }
}
