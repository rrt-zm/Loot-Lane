import Foundation

enum MetaService {
    static func bonuses(from profile: ProfileState) -> LoadoutBonuses {
        var bonus = LoadoutBonuses.none
        var stats = StatBlock.zero
        var startingPotions: [String] = []
        var deeperRank = 0

        for upgrade in GameContent.upgrades {
            let rank = profile.rank(of: upgrade.id)
            guard rank > 0 else { continue }
            let magnitude = upgrade.magnitudePerRank
            switch upgrade.kind {
            case .healthBonus: stats.maxHealth += Int(Double(rank) * magnitude)
            case .attackBonus: stats.attack += Int(Double(rank) * magnitude)
            case .armorBonus: stats.armor += Int(Double(rank) * magnitude)
            case .critBonus: stats.critChance += Double(rank) * magnitude
            case .startingGold: bonus.startingGold += Int(Double(rank) * magnitude)
            case .relicSlot: bonus.extraRelicSlots += rank
            case .potionSlot: bonus.extraPotionSlots += rank
            case .restCharge: bonus.extraRest += rank
            case .luck: bonus.luck += Double(rank) * magnitude
            case .startingPotion: if let id = upgrade.payloadId { startingPotions.append(id) }
            case .deeperFloors: deeperRank += rank
            case .soulYield, .unlockClass: break
            }
        }

        bonus.bonusStats = stats
        bonus.startingPotionIds = startingPotions
        bonus.maxReachableFloor = min(GameContent.maxFloorIndex, 4 + deeperRank)
        return bonus
    }

    static func soulYieldMultiplier(from profile: ProfileState) -> Double {
        var mult = 1.0
        for upgrade in GameContent.upgrades where upgrade.kind == .soulYield {
            mult += Double(profile.rank(of: upgrade.id)) * upgrade.magnitudePerRank
        }
        return mult
    }

    static func nextCost(profile: ProfileState, upgradeId: String) -> Int? {
        guard let upgrade = GameContent.upgradesById[upgradeId] else { return nil }
        let rank = profile.rank(of: upgradeId)
        guard rank < upgrade.maxRank, rank < upgrade.costs.count else { return nil }
        return upgrade.costs[rank]
    }

    static func canPurchase(profile: ProfileState, upgradeId: String) -> Bool {
        guard let cost = nextCost(profile: profile, upgradeId: upgradeId) else { return false }
        return profile.souls >= cost
    }

    @discardableResult
    static func purchase(_ profile: inout ProfileState, upgradeId: String) -> Bool {
        guard let upgrade = GameContent.upgradesById[upgradeId],
              let cost = nextCost(profile: profile, upgradeId: upgradeId),
              profile.souls >= cost else { return false }
        profile.souls -= cost
        profile.upgradeRanks[upgradeId, default: 0] += 1
        if upgrade.kind == .unlockClass, let classId = upgrade.payloadId, !profile.unlockedClassIds.contains(classId) {
            profile.unlockedClassIds.append(classId)
        }
        return true
    }

    static func soulsEarned(for run: RunState, profile: ProfileState) -> Int {
        let base = run.floorIndex * 8 + run.depth * 2 + run.kills + run.elitesSlain * 4 + run.bossesSlain * 15
        var total = Double(base)
        if run.outcome == .victorious { total *= 1.5 }
        total *= max(0.5, run.soulMultiplier)
        total *= soulYieldMultiplier(from: profile)
        if run.isDaily { total *= 1.2 }
        return max(1, Int(total))
    }

    static func todayKey() -> String {
        SeedFactory.dateKey(from: Date())
    }

    static func dailySeed() -> UInt64 {
        SeedFactory.dailySeed(for: todayKey())
    }
}
