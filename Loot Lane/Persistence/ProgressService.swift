import Foundation

struct ProgressDelta {
    var unlockedAchievements: [AchievementDef] = []
    var completedQuests: [QuestDef] = []
    var soulsFromQuests: Int = 0
}

enum AchievementMode {
    case set
    case maximum
    case add
}

enum ProgressService {
    static func mergeCodex(_ profile: inout ProfileState, run: RunState) {
        for id in run.discoveredEnemyIds where !profile.discoveredEnemyIds.contains(id) {
            profile.discoveredEnemyIds.append(id)
        }
        for id in run.discoveredItemIds {
            if GameContent.weapon(id) != nil, !profile.discoveredWeaponIds.contains(id) {
                profile.discoveredWeaponIds.append(id)
            } else if GameContent.relic(id) != nil, !profile.discoveredRelicIds.contains(id) {
                profile.discoveredRelicIds.append(id)
            } else if GameContent.potion(id) != nil, !profile.discoveredPotionIds.contains(id) {
                profile.discoveredPotionIds.append(id)
            }
        }
    }

    @discardableResult
    static func bumpAchievement(_ profile: inout ProfileState, metric: AchievementMetric, value: Int, mode: AchievementMode) -> [AchievementDef] {
        var unlocked: [AchievementDef] = []
        for achievement in GameContent.achievements where achievement.metric == metric {
            let current = profile.achievementProgress[achievement.id] ?? 0
            let updated: Int
            switch mode {
            case .set: updated = max(current, value)
            case .maximum: updated = max(current, value)
            case .add: updated = current + value
            }
            profile.achievementProgress[achievement.id] = updated
            if updated >= achievement.target, !profile.unlockedAchievementIds.contains(achievement.id) {
                profile.unlockedAchievementIds.append(achievement.id)
                unlocked.append(achievement)
            }
        }
        return unlocked
    }

    static func recordCombat(_ profile: inout ProfileState, report: CombatReport, enemy: EnemyDef) -> [AchievementDef] {
        var unlocked: [AchievementDef] = []
        if report.heroWon {
            unlocked += bumpAchievement(&profile, metric: .firstKill, value: 1, mode: .set)
            if enemy.tier == .boss {
                unlocked += bumpAchievement(&profile, metric: .firstBoss, value: 1, mode: .set)
            }
            if report.lethalByLifesteal {
                unlocked += bumpAchievement(&profile, metric: .lifestealLethal, value: 1, mode: .set)
            }
            if report.tookNoDamage {
                unlocked += bumpAchievement(&profile, metric: .noDamageRoom, value: 1, mode: .set)
            }
        }
        if profile.discoveredEnemyIds.count >= GameContent.enemies.count {
            unlocked += bumpAchievement(&profile, metric: .fullCodexEnemies, value: 1, mode: .set)
        }
        return unlocked
    }

    static func recordGold(_ profile: inout ProfileState, currentGold: Int) -> [AchievementDef] {
        bumpAchievement(&profile, metric: .richRun, value: currentGold, mode: .maximum)
    }

    static func recordFloor(_ profile: inout ProfileState, floor: Int) -> [AchievementDef] {
        var unlocked: [AchievementDef] = []
        if floor >= 3 { unlocked += bumpAchievement(&profile, metric: .reachFloor3, value: 1, mode: .set) }
        if floor >= 5 { unlocked += bumpAchievement(&profile, metric: .reachFloor5, value: 1, mode: .set) }
        if floor >= 7 { unlocked += bumpAchievement(&profile, metric: .reachFloor7, value: 1, mode: .set) }
        return unlocked
    }

    static func finishRun(_ profile: inout ProfileState, run: RunState, soulsEarned: Int, buildTag: String) -> ProgressDelta {
        var delta = ProgressDelta()

        profile.stats.runs += 1
        profile.stats.enemiesSlain += run.kills
        profile.stats.elitesSlain += run.elitesSlain
        profile.stats.bossesSlain += run.bossesSlain
        profile.stats.relicsFound += run.relicsFound
        profile.stats.goldEarned += run.goldEarned
        profile.stats.soulsEarned += soulsEarned
        profile.stats.bestDepth = max(profile.stats.bestDepth, run.depth)
        profile.stats.bestFloor = max(profile.stats.bestFloor, run.maxFloorReached)
        profile.stats.buildTagCounts[buildTag, default: 0] += 1
        if run.outcome == .victorious { profile.stats.wins += 1 } else { profile.stats.deaths += 1 }
        if !profile.playedClassIds.contains(run.classId) { profile.playedClassIds.append(run.classId) }

        mergeCodex(&profile, run: run)

        delta.unlockedAchievements += bumpAchievement(&profile, metric: .firstRun, value: 1, mode: .set)
        delta.unlockedAchievements += recordFloor(&profile, floor: run.maxFloorReached)
        delta.unlockedAchievements += bumpAchievement(&profile, metric: .collectRelics, value: profile.stats.relicsFound, mode: .maximum)
        delta.unlockedAchievements += bumpAchievement(&profile, metric: .soulsBanked, value: profile.stats.soulsEarned, mode: .maximum)
        if run.outcome == .victorious {
            delta.unlockedAchievements += bumpAchievement(&profile, metric: .firstWin, value: 1, mode: .set)
            if run.difficulty == .nightmare {
                delta.unlockedAchievements += bumpAchievement(&profile, metric: .nightmareWin, value: 1, mode: .set)
            }
        }
        if run.isDaily {
            delta.unlockedAchievements += bumpAchievement(&profile, metric: .dailyRun, value: 1, mode: .set)
        }

        updateQuests(&profile, run: run, buildTag: buildTag, delta: &delta)
        return delta
    }

    private static func updateQuests(_ profile: inout ProfileState, run: RunState, buildTag: String, delta: inout ProgressDelta) {
        for quest in GameContent.quests {
            guard !profile.claimedQuestIds.contains(quest.id) else { continue }
            let current = profile.questProgress[quest.id] ?? 0
            var updated = current
            switch quest.metric {
            case .reachFloor: updated = max(current, run.maxFloorReached)
            case .totalKills: updated = current + run.kills
            case .relicsCollected: updated = profile.stats.relicsFound
            case .goldEarned: updated = profile.stats.goldEarned
            case .runsCompleted: updated = profile.stats.runs
            case .elitesSlain: updated = profile.stats.elitesSlain
            case .bossesSlain: updated = profile.stats.bossesSlain
            case .winWithPoison: if run.outcome == .victorious && buildTag == "poison" { updated = quest.target }
            case .winWithFire: if run.outcome == .victorious && buildTag == "fire" { updated = quest.target }
            case .winWithArmor: if run.outcome == .victorious && buildTag == "armor" { updated = quest.target }
            }
            profile.questProgress[quest.id] = updated
            if updated >= quest.target {
                profile.claimedQuestIds.append(quest.id)
                profile.souls += quest.soulReward
                delta.completedQuests.append(quest)
                delta.soulsFromQuests += quest.soulReward
            }
        }
    }
}
