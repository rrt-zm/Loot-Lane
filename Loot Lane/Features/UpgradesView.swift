import SwiftUI

struct UpgradesView: View {
    @Environment(GameStore.self) private var store
    let onClose: () -> Void

    private var tiers: [Int] {
        Array(Set(GameContent.upgrades.map { $0.tier })).sorted()
    }

    var body: some View {
        ScreenScaffold(title: "Hub Upgrades", glyph: "hammer.fill", onClose: onClose) {
            ScrollView {
                VStack(spacing: 20) {
                    soulsHeader
                    ForEach(tiers, id: \.self) { tier in
                        tierSection(tier)
                    }
                }
                .padding(.horizontal, Metrics.pagePadding)
                .padding(.vertical, 16)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var soulsHeader: some View {
        InkPanel(tint: Theme.palette.panel) {
            HStack {
                Image(systemName: "flame.circle.fill").font(.system(size: 26)).foregroundStyle(Theme.palette.arcane)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(store.profile.souls) souls").font(.numeric(24)).foregroundStyle(Theme.palette.parchment)
                    Text("Spend them to grow stronger forever.").font(.body(12)).foregroundStyle(Theme.palette.mist)
                }
                Spacer()
            }
            .padding(16)
        }
    }

    private func tierSection(_ tier: Int) -> some View {
        let items = GameContent.upgrades.filter { $0.tier == tier }
        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(tierName(tier), glyph: tierGlyph(tier))
            ForEach(items) { upgrade in
                UpgradeRow(upgrade: upgrade,
                           rank: store.profile.rank(of: upgrade.id),
                           cost: MetaService.nextCost(profile: store.profile, upgradeId: upgrade.id),
                           canBuy: MetaService.canPurchase(profile: store.profile, upgradeId: upgrade.id),
                           unlockedClass: isUnlockedClass(upgrade)) {
                    store.purchaseUpgrade(upgrade.id)
                }
            }
        }
    }

    private func isUnlockedClass(_ upgrade: MetaUpgradeDef) -> Bool {
        guard upgrade.kind == .unlockClass, let id = upgrade.payloadId else { return false }
        return store.profile.unlockedClassIds.contains(id)
    }

    private func tierName(_ tier: Int) -> String {
        switch tier {
        case 0: return "Foundations"
        case 1: return "Adept Path"
        default: return "Master Path"
        }
    }

    private func tierGlyph(_ tier: Int) -> String {
        switch tier {
        case 0: return "leaf.fill"
        case 1: return "flame.fill"
        default: return "crown.fill"
        }
    }
}

struct UpgradeRow: View {
    let upgrade: MetaUpgradeDef
    let rank: Int
    let cost: Int?
    let canBuy: Bool
    let unlockedClass: Bool
    let onBuy: () -> Void

    private var maxed: Bool { rank >= upgrade.maxRank || unlockedClass }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.palette.torch.opacity(0.15)).frame(width: 50, height: 50)
                Image(systemName: upgrade.glyph).font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.palette.torch)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(upgrade.name).font(.heading(15)).foregroundStyle(Theme.palette.parchment)
                Text(upgrade.flavor).font(.body(11)).foregroundStyle(Theme.palette.mist).lineLimit(2)
                rankPips
            }
            Spacer(minLength: 0)
            buyButton
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.palette.panel)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(maxed ? Theme.palette.torch.opacity(0.5) : Theme.palette.panelEdge, lineWidth: 1))
        )
    }

    private var rankPips: some View {
        HStack(spacing: 4) {
            ForEach(0..<upgrade.maxRank, id: \.self) { i in
                Capsule()
                    .fill(i < rank ? Theme.palette.torch : Theme.palette.panelEdge)
                    .frame(width: 14, height: 5)
            }
        }
    }

    @ViewBuilder
    private var buyButton: some View {
        if maxed {
            VStack(spacing: 2) {
                Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.palette.torch)
                Text(unlockedClass ? "Owned" : "Maxed").font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(Theme.palette.mist)
            }
            .frame(width: 64)
        } else if let cost {
            Button(action: onBuy) {
                VStack(spacing: 2) {
                    Text("\(cost)").font(.numeric(15))
                    Text("souls").font(.system(size: 9, weight: .bold, design: .rounded))
                }
                .foregroundStyle(canBuy ? Theme.palette.ink : Theme.palette.mist)
                .frame(width: 64, height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(canBuy ? Theme.palette.arcane : Theme.palette.panelEdge))
            }
            .buttonStyle(.plain)
            .disabled(!canBuy)
        }
    }
}
