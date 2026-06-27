import Foundation

enum MetaContent {
    static let upgrades: [MetaUpgradeDef] = {
        var list: [MetaUpgradeDef] = []
        list.append(MetaUpgradeDef(id: "u_health", name: "Vital Reserves", flavor: "Begin each run with more health.",
                                   kind: .healthBonus, maxRank: 5, costs: [20, 40, 70, 110, 160], magnitudePerRank: 10,
                                   payloadId: nil, glyph: "heart.fill", tier: 0))
        list.append(MetaUpgradeDef(id: "u_attack", name: "Honed Instinct", flavor: "Start with sharper attacks.",
                                   kind: .attackBonus, maxRank: 5, costs: [25, 50, 85, 130, 190], magnitudePerRank: 2,
                                   payloadId: nil, glyph: "bolt.fill", tier: 0))
        list.append(MetaUpgradeDef(id: "u_armor", name: "Tempered Hide", flavor: "Start with extra armor.",
                                   kind: .armorBonus, maxRank: 4, costs: [30, 60, 100, 150], magnitudePerRank: 1,
                                   payloadId: nil, glyph: "shield.fill", tier: 0))
        list.append(MetaUpgradeDef(id: "u_crit", name: "Killer's Focus", flavor: "Improve your starting crit.",
                                   kind: .critBonus, maxRank: 4, costs: [35, 70, 120, 180], magnitudePerRank: 0.03,
                                   payloadId: nil, glyph: "scope", tier: 1))
        list.append(MetaUpgradeDef(id: "u_gold", name: "Deep Pockets", flavor: "Carry gold into each run.",
                                   kind: .startingGold, maxRank: 4, costs: [20, 45, 80, 130], magnitudePerRank: 25,
                                   payloadId: nil, glyph: "dollarsign.circle.fill", tier: 0))
        list.append(MetaUpgradeDef(id: "u_relic_slot", name: "Relic Bindings", flavor: "Equip an additional relic.",
                                   kind: .relicSlot, maxRank: 3, costs: [60, 140, 260], magnitudePerRank: 1,
                                   payloadId: nil, glyph: "circle.hexagongrid.fill", tier: 1))
        list.append(MetaUpgradeDef(id: "u_potion_slot", name: "Alchemist's Belt", flavor: "Carry an extra potion.",
                                   kind: .potionSlot, maxRank: 2, costs: [50, 120], magnitudePerRank: 1,
                                   payloadId: nil, glyph: "cross.vial.fill", tier: 1))
        list.append(MetaUpgradeDef(id: "u_rest", name: "Wanderer's Rest", flavor: "Gain extra rest charges.",
                                   kind: .restCharge, maxRank: 2, costs: [70, 160], magnitudePerRank: 1,
                                   payloadId: nil, glyph: "tent.fill", tier: 1))
        list.append(MetaUpgradeDef(id: "u_luck", name: "Favored Fortune", flavor: "Better loot rarity odds.",
                                   kind: .luck, maxRank: 4, costs: [40, 90, 150, 230], magnitudePerRank: 0.05,
                                   payloadId: nil, glyph: "sparkles", tier: 2))
        list.append(MetaUpgradeDef(id: "u_souls", name: "Soul Harvest", flavor: "Earn more souls per run.",
                                   kind: .soulYield, maxRank: 4, costs: [55, 110, 190, 300], magnitudePerRank: 0.1,
                                   payloadId: nil, glyph: "flame.circle.fill", tier: 2))
        list.append(MetaUpgradeDef(id: "u_potion_start", name: "Prepared Mind", flavor: "Begin with a Greater Elixir.",
                                   kind: .startingPotion, maxRank: 1, costs: [80], magnitudePerRank: 1,
                                   payloadId: "p_greater_heal", glyph: "cross.case.fill", tier: 2))
        list.append(MetaUpgradeDef(id: "u_depth", name: "Pathfinder's Sense", flavor: "Unlock access to deeper floors.",
                                   kind: .deeperFloors, maxRank: 3, costs: [120, 240, 400], magnitudePerRank: 1,
                                   payloadId: nil, glyph: "arrow.down.to.line", tier: 2))
        list.append(MetaUpgradeDef(id: "u_unlock_pyro", name: "Awaken the Pyromancer", flavor: "Unlock a new starting class.",
                                   kind: .unlockClass, maxRank: 1, costs: [60], magnitudePerRank: 1,
                                   payloadId: "c_pyromancer", glyph: "flame.fill", tier: 1))
        list.append(MetaUpgradeDef(id: "u_unlock_plague", name: "Awaken the Plaguebringer", flavor: "Unlock a new starting class.",
                                   kind: .unlockClass, maxRank: 1, costs: [90], magnitudePerRank: 1,
                                   payloadId: "c_plaguebringer", glyph: "drop.fill", tier: 1))
        list.append(MetaUpgradeDef(id: "u_unlock_frost", name: "Awaken the Frostward", flavor: "Unlock a new starting class.",
                                   kind: .unlockClass, maxRank: 1, costs: [120], magnitudePerRank: 1,
                                   payloadId: "c_frostward", glyph: "snowflake", tier: 2))
        list.append(MetaUpgradeDef(id: "u_unlock_blood", name: "Awaken the Bloodletter", flavor: "Unlock a new starting class.",
                                   kind: .unlockClass, maxRank: 1, costs: [160], magnitudePerRank: 1,
                                   payloadId: "c_bloodletter", glyph: "drop.triangle.fill", tier: 2))
        return list
    }()

    static let quests: [QuestDef] = {
        var list: [QuestDef] = []
        list.append(QuestDef(id: "q_floor3", name: "Into the Deep", detail: "Reach Floor 3 in a single run.", metric: .reachFloor, target: 3, soulReward: 30, glyph: "arrow.down.circle.fill"))
        list.append(QuestDef(id: "q_floor5", name: "Abyss Walker", detail: "Reach Floor 5 in a single run.", metric: .reachFloor, target: 5, soulReward: 60, glyph: "arrow.down.to.line"))
        list.append(QuestDef(id: "q_kills", name: "Cleaver", detail: "Slay 100 enemies in total.", metric: .totalKills, target: 100, soulReward: 40, glyph: "burst.fill"))
        list.append(QuestDef(id: "q_relics", name: "Collector", detail: "Collect 20 relics across all runs.", metric: .relicsCollected, target: 20, soulReward: 50, glyph: "circle.hexagongrid.fill"))
        list.append(QuestDef(id: "q_poison_win", name: "Death by a Thousand Cuts", detail: "Win a run with a poison build.", metric: .winWithPoison, target: 1, soulReward: 80, glyph: "drop.fill"))
        list.append(QuestDef(id: "q_fire_win", name: "Trial by Fire", detail: "Win a run with a fire build.", metric: .winWithFire, target: 1, soulReward: 80, glyph: "flame.fill"))
        list.append(QuestDef(id: "q_armor_win", name: "Immovable", detail: "Win a run with an armor build.", metric: .winWithArmor, target: 1, soulReward: 80, glyph: "shield.fill"))
        list.append(QuestDef(id: "q_gold", name: "Tomb Raider", detail: "Earn 1000 gold across all runs.", metric: .goldEarned, target: 1000, soulReward: 35, glyph: "dollarsign.circle.fill"))
        list.append(QuestDef(id: "q_runs", name: "Persistent", detail: "Complete 10 runs.", metric: .runsCompleted, target: 10, soulReward: 30, glyph: "arrow.clockwise"))
        list.append(QuestDef(id: "q_elites", name: "Giant Slayer", detail: "Defeat 15 elite enemies.", metric: .elitesSlain, target: 15, soulReward: 55, glyph: "crown.fill"))
        list.append(QuestDef(id: "q_bosses", name: "Kingbreaker", detail: "Defeat 5 floor bosses.", metric: .bossesSlain, target: 5, soulReward: 70, glyph: "skull.fill"))
        return list
    }()

    static let achievements: [AchievementDef] = {
        var list: [AchievementDef] = []
        list.append(AchievementDef(id: "a_first_run", name: "First Descent", detail: "Finish your first run.", metric: .firstRun, target: 1, glyph: "figure.walk"))
        list.append(AchievementDef(id: "a_first_kill", name: "Blooded", detail: "Defeat your first enemy.", metric: .firstKill, target: 1, glyph: "burst.fill"))
        list.append(AchievementDef(id: "a_floor3", name: "Spelunker", detail: "Reach Floor 3.", metric: .reachFloor3, target: 1, glyph: "arrow.down.circle"))
        list.append(AchievementDef(id: "a_floor5", name: "Deep Diver", detail: "Reach Floor 5.", metric: .reachFloor5, target: 1, glyph: "arrow.down.to.line"))
        list.append(AchievementDef(id: "a_floor7", name: "Throne Seeker", detail: "Reach Floor 7.", metric: .reachFloor7, target: 1, glyph: "arrow.down.forward.circle"))
        list.append(AchievementDef(id: "a_first_boss", name: "Gatekeeper", detail: "Defeat your first boss.", metric: .firstBoss, target: 1, glyph: "skull"))
        list.append(AchievementDef(id: "a_relics", name: "Curator", detail: "Collect 30 relics.", metric: .collectRelics, target: 30, glyph: "circle.hexagongrid.fill"))
        list.append(AchievementDef(id: "a_first_win", name: "Conqueror", detail: "Win a full run.", metric: .firstWin, target: 1, glyph: "crown.fill"))
        list.append(AchievementDef(id: "a_nightmare", name: "Fearless", detail: "Win a run on Nightmare.", metric: .nightmareWin, target: 1, glyph: "moon.stars.fill"))
        list.append(AchievementDef(id: "a_lifesteal", name: "Lifedrinker", detail: "Land a lifesteal killing blow.", metric: .lifestealLethal, target: 1, glyph: "drop.triangle.fill"))
        list.append(AchievementDef(id: "a_codex", name: "Loremaster", detail: "Discover every enemy.", metric: .fullCodexEnemies, target: 1, glyph: "book.fill"))
        list.append(AchievementDef(id: "a_souls", name: "Soul Hoarder", detail: "Bank 500 souls total.", metric: .soulsBanked, target: 500, glyph: "flame.circle.fill"))
        list.append(AchievementDef(id: "a_daily", name: "Daily Delver", detail: "Complete a Daily Run.", metric: .dailyRun, target: 1, glyph: "calendar"))
        list.append(AchievementDef(id: "a_flawless", name: "Untouchable", detail: "Clear a combat room without taking damage.", metric: .noDamageRoom, target: 1, glyph: "sparkles"))
        list.append(AchievementDef(id: "a_rich", name: "Dragon's Hoard", detail: "Hold 300 gold at once.", metric: .richRun, target: 300, glyph: "dollarsign.circle.fill"))
        return list
    }()
}
