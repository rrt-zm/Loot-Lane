import Foundation

struct GameSettings: Codable, Hashable {
    var soundEnabled: Bool
    var musicEnabled: Bool
    var hapticsEnabled: Bool
    var reducedMotion: Bool
    var gestureSensitivity: Double
    var leftHanded: Bool
    var lighterTheme: Bool
    var highQuality: Bool

    static let initial = GameSettings(
        soundEnabled: true, musicEnabled: true, hapticsEnabled: true, reducedMotion: false,
        gestureSensitivity: 0.5, leftHanded: false, lighterTheme: false, highQuality: true
    )
}

struct LifetimeStats: Codable, Hashable {
    var runs: Int
    var wins: Int
    var deaths: Int
    var bestDepth: Int
    var bestFloor: Int
    var enemiesSlain: Int
    var elitesSlain: Int
    var bossesSlain: Int
    var relicsFound: Int
    var goldEarned: Int
    var soulsEarned: Int
    var timePlayed: Double
    var buildTagCounts: [String: Int]

    static let initial = LifetimeStats(
        runs: 0, wins: 0, deaths: 0, bestDepth: 0, bestFloor: 0, enemiesSlain: 0, elitesSlain: 0,
        bossesSlain: 0, relicsFound: 0, goldEarned: 0, soulsEarned: 0, timePlayed: 0, buildTagCounts: [:]
    )

    var favoriteBuildTag: String {
        buildTagCounts.max { $0.value < $1.value }?.key ?? "balanced"
    }
}

struct RunRecord: Codable, Identifiable, Hashable {
    var id: String
    var date: Date
    var classId: String
    var className: String
    var floorReached: Int
    var depth: Int
    var kills: Int
    var gold: Int
    var soulsEarned: Int
    var outcome: RunOutcome
    var causeOfDeath: String
    var buildTag: String
    var difficulty: GameDifficulty
    var isDaily: Bool
}

struct ProfileState: Codable, Hashable {
    var schemaVersion: Int
    var souls: Int
    var upgradeRanks: [String: Int]
    var unlockedClassIds: [String]
    var playedClassIds: [String]
    var questProgress: [String: Int]
    var claimedQuestIds: [String]
    var achievementProgress: [String: Int]
    var unlockedAchievementIds: [String]
    var discoveredEnemyIds: [String]
    var discoveredWeaponIds: [String]
    var discoveredRelicIds: [String]
    var discoveredPotionIds: [String]
    var stats: LifetimeStats
    var settings: GameSettings
    var tutorialSeen: Bool
    var dailyCompletedKey: String

    static let initial = ProfileState(
        schemaVersion: 1,
        souls: 0,
        upgradeRanks: [:],
        unlockedClassIds: ["c_knight", "c_rogue"],
        playedClassIds: [],
        questProgress: [:],
        claimedQuestIds: [],
        achievementProgress: [:],
        unlockedAchievementIds: [],
        discoveredEnemyIds: [],
        discoveredWeaponIds: [],
        discoveredRelicIds: [],
        discoveredPotionIds: [],
        stats: .initial,
        settings: .initial,
        tutorialSeen: false,
        dailyCompletedKey: ""
    )

    func rank(of upgradeId: String) -> Int { upgradeRanks[upgradeId] ?? 0 }

    func isClassUnlocked(_ id: String) -> Bool {
        unlockedClassIds.contains(id) || (GameContent.classDef(id)?.unlockCost ?? 1) == 0
    }
}
