import Foundation

struct WeaponDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var rarity: Rarity
    var school: DamageSchool
    var flavor: String
    var modifiers: Modifiers
    var category: ItemCategory { .weapon }
}

enum PotionKind: String, Codable, CaseIterable, Hashable {
    case heal
    case greaterHeal
    case cleanse
    case rage
    case ironskin
    case swiftness
    case fortune
    case emberFlask
    case venomFlask

    var title: String {
        switch self {
        case .heal: return "Healing Draught"
        case .greaterHeal: return "Greater Elixir"
        case .cleanse: return "Cleansing Tonic"
        case .rage: return "Brew of Fury"
        case .ironskin: return "Ironskin Oil"
        case .swiftness: return "Swift Tincture"
        case .fortune: return "Fortune Phial"
        case .emberFlask: return "Ember Flask"
        case .venomFlask: return "Venom Flask"
        }
    }

    var glyph: String {
        switch self {
        case .heal, .greaterHeal: return "cross.vial.fill"
        case .cleanse: return "sparkle.magnifyingglass"
        case .rage: return "flame.fill"
        case .ironskin: return "shield.fill"
        case .swiftness: return "hare.fill"
        case .fortune: return "dollarsign.circle.fill"
        case .emberFlask: return "flame.circle.fill"
        case .venomFlask: return "drop.circle.fill"
        }
    }
}

struct PotionDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var rarity: Rarity
    var kind: PotionKind
    var magnitude: Int
    var flavor: String
    var category: ItemCategory { .potion }
}

struct RelicDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var rarity: Rarity
    var synergyTag: String
    var flavor: String
    var modifiers: Modifiers
    var category: ItemCategory { .relic }
}

struct SkillDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var school: DamageSchool
    var flavor: String
    var modifiers: Modifiers
}

struct ClassDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var flavor: String
    var baseStats: StatBlock
    var startingWeaponId: String
    var startingRelicIds: [String]
    var startingSkillIds: [String]
    var startingPotionIds: [String]
    var restCharges: Int
    var unlockCost: Int
    var glyph: String
    var accentHex: String
    var signatureSchool: DamageSchool
}

enum EnemyTier: String, Codable, Hashable {
    case normal
    case elite
    case boss
}

struct EnemyDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var archetype: EnemyArchetype
    var school: DamageSchool
    var baseStats: StatBlock
    var onHitStatus: StatusApplication?
    var tier: EnemyTier
    var floorMin: Int
    var floorMax: Int
    var glyph: String
    var flavor: String
}

struct FloorDef: Identifiable, Codable, Hashable {
    var id: String { String(index) }
    var index: Int
    var name: String
    var theme: String
    var paletteId: String
    var normalEnemyIds: [String]
    var eliteEnemyIds: [String]
    var bossId: String
    var minRooms: Int
    var maxRooms: Int
    var flavor: String
}

enum MetaUpgradeKind: String, Codable, Hashable {
    case unlockClass
    case relicSlot
    case potionSlot
    case restCharge
    case startingGold
    case healthBonus
    case attackBonus
    case armorBonus
    case critBonus
    case deeperFloors
    case luck
    case startingPotion
    case soulYield
}

struct MetaUpgradeDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var flavor: String
    var kind: MetaUpgradeKind
    var maxRank: Int
    var costs: [Int]
    var magnitudePerRank: Double
    var payloadId: String?
    var glyph: String
    var tier: Int
}

enum QuestMetric: String, Codable, Hashable {
    case reachFloor
    case totalKills
    case relicsCollected
    case winWithPoison
    case winWithFire
    case winWithArmor
    case goldEarned
    case runsCompleted
    case elitesSlain
    case bossesSlain
}

struct QuestDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var detail: String
    var metric: QuestMetric
    var target: Int
    var soulReward: Int
    var glyph: String
}

enum AchievementMetric: String, Codable, Hashable {
    case firstRun
    case firstKill
    case reachFloor3
    case reachFloor5
    case reachFloor7
    case firstBoss
    case collectRelics
    case firstWin
    case nightmareWin
    case lifestealLethal
    case fullCodexEnemies
    case soulsBanked
    case dailyRun
    case noDamageRoom
    case richRun
}

struct AchievementDef: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var detail: String
    var metric: AchievementMetric
    var target: Int
    var glyph: String
}
