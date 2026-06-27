import Foundation

struct HeroProfile {
    var maxHealth: Int
    var attack: Int
    var armor: Int
    var critChance: Double
    var critMultiplier: Double
    var speed: Int
    var modifiers: Modifiers
    var school: DamageSchool
    var buildTags: Set<String>

    var primaryTag: String {
        buildTags.first ?? "balanced"
    }
}

enum HeroBuilder {
    static func modifiers(for run: RunState) -> Modifiers {
        var combined = Modifiers(flatStats: run.baseStats)
        if let weapon = GameContent.weapon(run.equippedWeaponId) {
            combined = combined + weapon.modifiers
        }
        for relicId in run.relicIds {
            if let relic = GameContent.relic(relicId) {
                combined = combined + relic.modifiers
            }
        }
        for skillId in run.skillIds {
            if let skill = GameContent.skill(skillId) {
                combined = combined + skill.modifiers
            }
        }
        return combined
    }

    static func profile(for run: RunState) -> HeroProfile {
        let combined = modifiers(for: run)
        let stats = combined.flatStats
        let weaponSchool = GameContent.weapon(run.equippedWeaponId)?.school ?? .physical
        return HeroProfile(
            maxHealth: max(1, stats.maxHealth),
            attack: max(1, stats.attack),
            armor: max(0, stats.armor),
            critChance: min(0.95, max(0, stats.critChance)),
            critMultiplier: max(1.2, stats.critMultiplier),
            speed: stats.speed,
            modifiers: combined,
            school: weaponSchool,
            buildTags: buildTags(for: run, modifiers: combined, weaponSchool: weaponSchool)
        )
    }

    static func effectiveMaxHealth(for run: RunState) -> Int {
        max(1, modifiers(for: run).flatStats.maxHealth)
    }

    private static func buildTags(for run: RunState, modifiers: Modifiers, weaponSchool: DamageSchool) -> Set<String> {
        var scores: [String: Int] = [:]
        scores[weaponSchool.rawValue, default: 0] += 2
        for status in modifiers.onHitStatuses {
            switch status.kind {
            case .burn: scores["fire", default: 0] += status.stacks
            case .poison: scores["poison", default: 0] += status.stacks
            case .freeze: scores["frost", default: 0] += status.stacks
            default: break
            }
        }
        for relicId in run.relicIds {
            if let tag = GameContent.relic(relicId)?.synergyTag {
                scores[tag, default: 0] += 2
            }
        }
        if modifiers.flatStats.armor >= 6 { scores["armor", default: 0] += 3 }
        if modifiers.lifestealPercent >= 0.2 { scores["lifesteal", default: 0] += 3 }
        if modifiers.flatStats.critChance >= 0.2 { scores["crit", default: 0] += 2 }
        let maxScore = scores.values.max() ?? 0
        guard maxScore > 0 else { return ["balanced"] }
        return Set(scores.filter { $0.value >= maxScore - 1 && $0.value >= 3 }.map { $0.key })
    }
}
