import Foundation

struct StatusApplication: Codable, Hashable {
    var kind: StatusKind
    var stacks: Int
}

struct Modifiers: Codable, Hashable {
    var flatStats: StatBlock = .zero
    var onHitStatuses: [StatusApplication] = []
    var onCritStatuses: [StatusApplication] = []
    var selfBuffsAtStart: [StatusApplication] = []
    var lifestealPercent: Double = 0
    var thornsPercent: Double = 0
    var executeThreshold: Double = 0
    var extraStrikes: Int = 0
    var bonusVsArchetype: [String: Double] = [:]
    var statusPotency: [String: Int] = [:]
    var statusDamageBonus: Double = 0
    var onKillHeal: Int = 0
    var damageReductionPercent: Double = 0
    var dodgeChance: Double = 0
    var schoolAffinity: [String: Double] = [:]
    var goldFind: Double = 0
    var rerollDamageOnLow: Bool = false

    static let empty = Modifiers()

    static func + (lhs: Modifiers, rhs: Modifiers) -> Modifiers {
        var result = lhs
        result.flatStats = lhs.flatStats + rhs.flatStats
        result.onHitStatuses = lhs.onHitStatuses + rhs.onHitStatuses
        result.onCritStatuses = lhs.onCritStatuses + rhs.onCritStatuses
        result.selfBuffsAtStart = lhs.selfBuffsAtStart + rhs.selfBuffsAtStart
        result.lifestealPercent = lhs.lifestealPercent + rhs.lifestealPercent
        result.thornsPercent = lhs.thornsPercent + rhs.thornsPercent
        result.executeThreshold = max(lhs.executeThreshold, rhs.executeThreshold)
        result.extraStrikes = lhs.extraStrikes + rhs.extraStrikes
        result.statusDamageBonus = lhs.statusDamageBonus + rhs.statusDamageBonus
        result.onKillHeal = lhs.onKillHeal + rhs.onKillHeal
        result.damageReductionPercent = lhs.damageReductionPercent + rhs.damageReductionPercent
        result.dodgeChance = lhs.dodgeChance + rhs.dodgeChance
        result.goldFind = lhs.goldFind + rhs.goldFind
        result.rerollDamageOnLow = lhs.rerollDamageOnLow || rhs.rerollDamageOnLow
        result.bonusVsArchetype = lhs.bonusVsArchetype.merging(rhs.bonusVsArchetype) { $0 + $1 }
        result.statusPotency = lhs.statusPotency.merging(rhs.statusPotency) { $0 + $1 }
        result.schoolAffinity = lhs.schoolAffinity.merging(rhs.schoolAffinity) { $0 + $1 }
        return result
    }
}
