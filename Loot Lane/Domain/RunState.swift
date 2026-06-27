import Foundation

enum RoomRisk: String, Codable, Hashable {
    case neutral
    case safe
    case risky
}

struct RoomInstance: Identifiable, Codable, Hashable {
    var id: String
    var kind: RoomKind
    var enemyId: String?
    var goldReward: Int
    var rewardSeed: UInt64
    var risk: RoomRisk
    var label: String
    var resolved: Bool
    var shopWeaponIds: [String]
    var shopPotionIds: [String]
    var shopRelicIds: [String]
    var shopPrices: [Int]
    var shrineTitle: String
    var shrineOptionLabels: [String]
    var trapDamage: Int

    init(id: String, kind: RoomKind, enemyId: String? = nil, goldReward: Int = 0, rewardSeed: UInt64 = 0, risk: RoomRisk = .neutral, label: String = "") {
        self.id = id
        self.kind = kind
        self.enemyId = enemyId
        self.goldReward = goldReward
        self.rewardSeed = rewardSeed
        self.risk = risk
        self.label = label
        self.resolved = false
        self.shopWeaponIds = []
        self.shopPotionIds = []
        self.shopRelicIds = []
        self.shopPrices = []
        self.shrineTitle = ""
        self.shrineOptionLabels = []
        self.trapDamage = 0
    }
}

struct LaneNode: Identifiable, Codable, Hashable {
    var id: String
    var index: Int
    var isFork: Bool
    var main: RoomInstance
    var left: RoomInstance?
    var right: RoomInstance?
    var chosenSide: SwipeDirection?
    var cleared: Bool

    var activeRoom: RoomInstance {
        if isFork {
            switch chosenSide {
            case .left: return left ?? main
            case .right: return right ?? main
            default: return main
            }
        }
        return main
    }
}

struct DungeonLayout: Codable, Hashable {
    var floorIndex: Int
    var nodes: [LaneNode]
    var bossNodeIndex: Int
}

struct RunLogEntry: Identifiable, Codable, Hashable {
    var id: String
    var text: String
    var iconName: String
    var tone: LogTone
}

enum LogTone: String, Codable, Hashable {
    case neutral
    case good
    case bad
    case loot
    case danger
}

struct RunState: Codable, Hashable {
    var seed: UInt64
    var difficulty: GameDifficulty
    var isDaily: Bool
    var challengeModifierIds: [String]

    var classId: String
    var heroName: String

    var currentHealth: Int
    var baseStats: StatBlock

    var equippedWeaponId: String
    var relicIds: [String]
    var potionIds: [String]
    var skillIds: [String]

    var relicSlots: Int
    var potionSlots: Int
    var restCharges: Int
    var maxRestCharges: Int
    var luck: Double
    var goldFind: Double
    var enemyScaleBonus: Double
    var soulMultiplier: Double
    var lootBonus: Double

    var gold: Int
    var floorIndex: Int
    var depth: Int
    var level: Int
    var xp: Int
    var xpToNext: Int

    var dungeon: DungeonLayout
    var position: Int
    var maxFloor: Int

    var kills: Int
    var elitesSlain: Int
    var bossesSlain: Int
    var relicsFound: Int
    var goldEarned: Int
    var startedAt: Date
    var outcome: RunOutcome?
    var causeOfDeath: String

    var discoveredEnemyIds: [String]
    var discoveredItemIds: [String]

    var pendingBuff: Modifiers
    var pendingBuffFights: Int
    var pendingEnemyStatuses: [StatusApplication]

    var log: [RunLogEntry]

    var maxFloorReached: Int

    var currentNode: LaneNode? {
        guard position >= 0, position < dungeon.nodes.count else { return nil }
        return dungeon.nodes[position]
    }

    var nextNode: LaneNode? {
        let n = position + 1
        guard n >= 0, n < dungeon.nodes.count else { return nil }
        return dungeon.nodes[n]
    }
}
