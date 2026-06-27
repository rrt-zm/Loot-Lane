import SwiftUI

enum Rarity: String, Codable, CaseIterable, Hashable {
    case common
    case uncommon
    case rare
    case epic
    case legendary

    var title: String {
        switch self {
        case .common: return "Common"
        case .uncommon: return "Uncommon"
        case .rare: return "Rare"
        case .epic: return "Epic"
        case .legendary: return "Legendary"
        }
    }

    var weight: Int {
        switch self {
        case .common: return 50
        case .uncommon: return 30
        case .rare: return 14
        case .epic: return 5
        case .legendary: return 1
        }
    }

    var order: Int {
        switch self {
        case .common: return 0
        case .uncommon: return 1
        case .rare: return 2
        case .epic: return 3
        case .legendary: return 4
        }
    }
}

enum DamageSchool: String, Codable, CaseIterable, Hashable {
    case physical
    case fire
    case poison
    case frost
    case arcane

    var title: String {
        switch self {
        case .physical: return "Physical"
        case .fire: return "Fire"
        case .poison: return "Poison"
        case .frost: return "Frost"
        case .arcane: return "Arcane"
        }
    }

    var glyph: String {
        switch self {
        case .physical: return "burst.fill"
        case .fire: return "flame.fill"
        case .poison: return "drop.fill"
        case .frost: return "snowflake"
        case .arcane: return "sparkles"
        }
    }
}

enum StatusKind: String, Codable, CaseIterable, Hashable {
    case burn
    case poison
    case freeze
    case bleed
    case shieldUp
    case enrage
    case regen
    case weaken

    var title: String {
        switch self {
        case .burn: return "Burn"
        case .poison: return "Poison"
        case .freeze: return "Freeze"
        case .bleed: return "Bleed"
        case .shieldUp: return "Guard"
        case .enrage: return "Enrage"
        case .regen: return "Regen"
        case .weaken: return "Weaken"
        }
    }

    var glyph: String {
        switch self {
        case .burn: return "flame.fill"
        case .poison: return "drop.triangle.fill"
        case .freeze: return "snowflake"
        case .bleed: return "bandage.fill"
        case .shieldUp: return "shield.lefthalf.filled"
        case .enrage: return "bolt.fill"
        case .regen: return "heart.circle.fill"
        case .weaken: return "arrow.down.heart.fill"
        }
    }

    var isHarmful: Bool {
        switch self {
        case .burn, .poison, .freeze, .bleed, .weaken: return true
        case .shieldUp, .enrage, .regen: return false
        }
    }
}

enum RoomKind: String, Codable, CaseIterable, Hashable {
    case combat
    case elite
    case fork
    case treasure
    case shrine
    case shop
    case rest
    case trap
    case boss

    var title: String {
        switch self {
        case .combat: return "Combat"
        case .elite: return "Elite"
        case .fork: return "Fork"
        case .treasure: return "Treasure"
        case .shrine: return "Shrine"
        case .shop: return "Shop"
        case .rest: return "Rest"
        case .trap: return "Trap"
        case .boss: return "Boss"
        }
    }

    var glyph: String {
        switch self {
        case .combat: return "figure.fencing"
        case .elite: return "crown.fill"
        case .fork: return "arrow.triangle.branch"
        case .treasure: return "shippingbox.fill"
        case .shrine: return "flame.circle.fill"
        case .shop: return "cart.fill"
        case .rest: return "tent.fill"
        case .trap: return "burst.fill"
        case .boss: return "skull.fill"
        }
    }
}

enum ItemCategory: String, Codable, CaseIterable, Hashable {
    case weapon
    case potion
    case relic
}

enum EnemyArchetype: String, Codable, CaseIterable, Hashable {
    case brute
    case skirmisher
    case caster
    case warden
    case swarm
    case champion
    case overlord

    var title: String {
        switch self {
        case .brute: return "Brute"
        case .skirmisher: return "Skirmisher"
        case .caster: return "Caster"
        case .warden: return "Warden"
        case .swarm: return "Swarm"
        case .champion: return "Champion"
        case .overlord: return "Overlord"
        }
    }
}

enum SwipeDirection: String, Codable, Hashable {
    case up
    case down
    case left
    case right
}

enum RunOutcome: String, Codable, Hashable {
    case died
    case victorious
    case abandoned

    var title: String {
        switch self {
        case .died: return "Fallen"
        case .victorious: return "Triumphant"
        case .abandoned: return "Abandoned"
        }
    }
}

enum GameDifficulty: String, Codable, CaseIterable, Hashable {
    case adventurer
    case veteran
    case nightmare

    var title: String {
        switch self {
        case .adventurer: return "Adventurer"
        case .veteran: return "Veteran"
        case .nightmare: return "Nightmare"
        }
    }

    var enemyScale: Double {
        switch self {
        case .adventurer: return 0.85
        case .veteran: return 1.0
        case .nightmare: return 1.25
        }
    }

    var soulBonus: Double {
        switch self {
        case .adventurer: return 1.0
        case .veteran: return 1.35
        case .nightmare: return 1.8
        }
    }
}

struct StatBlock: Codable, Hashable {
    var maxHealth: Int
    var attack: Int
    var armor: Int
    var critChance: Double
    var critMultiplier: Double
    var speed: Int

    static let zero = StatBlock(maxHealth: 0, attack: 0, armor: 0, critChance: 0, critMultiplier: 0, speed: 0)

    static func + (lhs: StatBlock, rhs: StatBlock) -> StatBlock {
        StatBlock(
            maxHealth: lhs.maxHealth + rhs.maxHealth,
            attack: lhs.attack + rhs.attack,
            armor: lhs.armor + rhs.armor,
            critChance: lhs.critChance + rhs.critChance,
            critMultiplier: lhs.critMultiplier + rhs.critMultiplier,
            speed: lhs.speed + rhs.speed
        )
    }
}
