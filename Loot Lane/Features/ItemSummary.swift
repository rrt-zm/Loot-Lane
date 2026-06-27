import Foundation

enum ItemSummary {
    static func modifierText(_ modifiers: Modifiers) -> String {
        var parts: [String] = []
        let s = modifiers.flatStats
        if s.maxHealth != 0 { parts.append("\(signed(s.maxHealth)) HP") }
        if s.attack != 0 { parts.append("\(signed(s.attack)) ATK") }
        if s.armor != 0 { parts.append("\(signed(s.armor)) ARM") }
        if s.critChance != 0 { parts.append("\(signed(Int(s.critChance * 100)))% Crit") }
        if s.speed != 0 { parts.append("\(signed(s.speed)) SPD") }
        for status in modifiers.onHitStatuses { parts.append("\(status.kind.title) \(status.stacks)") }
        for status in modifiers.onCritStatuses { parts.append("Crit: \(status.kind.title) \(status.stacks)") }
        if modifiers.lifestealPercent > 0 { parts.append("Lifesteal \(Int(modifiers.lifestealPercent * 100))%") }
        if modifiers.thornsPercent > 0 { parts.append("Thorns \(Int(modifiers.thornsPercent * 100))%") }
        if modifiers.executeThreshold > 0 { parts.append("Execute \(Int(modifiers.executeThreshold * 100))%") }
        if modifiers.extraStrikes > 0 { parts.append("+\(modifiers.extraStrikes) Strike") }
        if modifiers.statusDamageBonus > 0 { parts.append("+\(Int(modifiers.statusDamageBonus * 100))% Status Dmg") }
        if modifiers.damageReductionPercent > 0 { parts.append("\(Int(modifiers.damageReductionPercent * 100))% Resist") }
        if modifiers.dodgeChance > 0 { parts.append("Dodge \(Int(modifiers.dodgeChance * 100))%") }
        if modifiers.onKillHeal > 0 { parts.append("Heal \(modifiers.onKillHeal) on Kill") }
        if modifiers.goldFind > 0 { parts.append("+\(Int(modifiers.goldFind * 100))% Gold") }
        for buff in modifiers.selfBuffsAtStart { parts.append("Start: \(buff.kind.title) \(buff.stacks)") }
        if parts.isEmpty { return "No bonuses" }
        return parts.joined(separator: " · ")
    }

    static func potionText(_ potion: PotionDef) -> String {
        switch potion.kind {
        case .heal, .greaterHeal: return "Restore \(potion.magnitude) HP"
        case .cleanse: return "Heal and renew"
        case .rage: return "+\(potion.magnitude * 2) ATK (2 fights)"
        case .ironskin: return "+\(potion.magnitude) ARM (2 fights)"
        case .swiftness: return "+\(potion.magnitude) SPD & Dodge (2 fights)"
        case .fortune: return "+\(potion.magnitude) gold"
        case .emberFlask: return "Burn \(potion.magnitude) on next foe"
        case .venomFlask: return "Poison \(potion.magnitude) on next foe"
        }
    }

    static func effectText(for option: RewardOption) -> String? {
        switch option.kind {
        case .weapon: return GameContent.weapon(option.payloadId).map { modifierText($0.modifiers) }
        case .relic: return GameContent.relic(option.payloadId).map { modifierText($0.modifiers) }
        case .skill: return GameContent.skill(option.payloadId).map { modifierText($0.modifiers) }
        case .potion: return GameContent.potion(option.payloadId).map { potionText($0) }
        case .gold, .heal, .maxHealth: return nil
        }
    }

    private static func signed(_ value: Int) -> String {
        value >= 0 ? "+\(value)" : "\(value)"
    }
}
