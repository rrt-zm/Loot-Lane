import Foundation

struct LoadoutBonuses {
    var bonusStats: StatBlock
    var startingGold: Int
    var extraRelicSlots: Int
    var extraPotionSlots: Int
    var extraRest: Int
    var luck: Double
    var goldFind: Double
    var startingPotionIds: [String]
    var maxReachableFloor: Int

    static let none = LoadoutBonuses(bonusStats: .zero, startingGold: 0, extraRelicSlots: 0, extraPotionSlots: 0,
                                     extraRest: 0, luck: 0, goldFind: 0, startingPotionIds: [], maxReachableFloor: 4)
}

struct EngineFeedback {
    var text: String
    var glyph: String
    var tone: LogTone
}

enum RunEngine {
    static let baseRelicSlots = 2
    static let basePotionSlots = 2

    static func xpForLevel(_ level: Int) -> Int { 10 + (level - 1) * 6 }

    static func makeRun(classDef: ClassDef, difficulty: GameDifficulty, isDaily: Bool, challengeIds: [String],
                        seed: UInt64, bonuses: LoadoutBonuses, startDate: Date) -> RunState {
        var enemyScaleBonus = 0.0
        var soulMultiplier = difficulty.soulBonus
        var lootBonus = 0.0
        var healthPenalty = 0.0
        var noRest = false
        for id in challengeIds {
            if let mod = ChallengeContent.modifier(id) {
                enemyScaleBonus += mod.enemyScale
                soulMultiplier += mod.soulMultiplier
                lootBonus += mod.lootBonus
                healthPenalty += mod.startingHealthPenalty
                if id == "ch_ironman" { noRest = true }
            }
        }

        let baseStats = classDef.baseStats + bonuses.bonusStats
        let rootRng = SeededRNG(seed: seed)
        let floorSeed = rootRng.subSeed(1013)
        let dungeon = DungeonGenerator.generate(floorIndex: 1, seed: floorSeed, difficulty: difficulty)

        var startingPotions = classDef.startingPotionIds + bonuses.startingPotionIds
        let potionSlots = basePotionSlots + bonuses.extraPotionSlots
        if startingPotions.count > potionSlots { startingPotions = Array(startingPotions.prefix(potionSlots)) }

        var run = RunState(
            seed: seed,
            difficulty: difficulty,
            isDaily: isDaily,
            challengeModifierIds: challengeIds,
            classId: classDef.id,
            heroName: classDef.name,
            currentHealth: 1,
            baseStats: baseStats,
            equippedWeaponId: classDef.startingWeaponId,
            relicIds: classDef.startingRelicIds,
            potionIds: startingPotions,
            skillIds: classDef.startingSkillIds,
            relicSlots: max(classDef.startingRelicIds.count, baseRelicSlots + bonuses.extraRelicSlots),
            potionSlots: potionSlots,
            restCharges: noRest ? 0 : classDef.restCharges + bonuses.extraRest,
            maxRestCharges: noRest ? 0 : classDef.restCharges + bonuses.extraRest,
            luck: bonuses.luck,
            goldFind: bonuses.goldFind,
            enemyScaleBonus: enemyScaleBonus,
            soulMultiplier: soulMultiplier,
            lootBonus: lootBonus,
            gold: bonuses.startingGold,
            floorIndex: 1,
            depth: 0,
            level: 1,
            xp: 0,
            xpToNext: xpForLevel(1),
            dungeon: dungeon,
            position: 0,
            maxFloor: min(GameContent.maxFloorIndex, max(1, bonuses.maxReachableFloor)),
            kills: 0,
            elitesSlain: 0,
            bossesSlain: 0,
            relicsFound: 0,
            goldEarned: 0,
            startedAt: startDate,
            outcome: nil,
            causeOfDeath: "",
            discoveredEnemyIds: [],
            discoveredItemIds: [],
            pendingBuff: .empty,
            pendingBuffFights: 0,
            pendingEnemyStatuses: [],
            log: [],
            maxFloorReached: 1
        )

        let maxHealth = HeroBuilder.effectiveMaxHealth(for: run)
        run.currentHealth = max(1, Int(Double(maxHealth) * (1.0 - healthPenalty)))
        for relicId in run.relicIds { run.discoveredItemIds.append(relicId) }
        run.discoveredItemIds.append(run.equippedWeaponId)
        run.discoveredItemIds.append(contentsOf: run.potionIds)
        run.discoveredItemIds = Array(Set(run.discoveredItemIds))
        appendLog(&run, text: "You enter \(GameContent.floor(1).name).", icon: "door.left.hand.open", tone: .neutral)
        return run
    }

    static func appendLog(_ run: inout RunState, text: String, icon: String, tone: LogTone) {
        let entry = RunLogEntry(id: "l\(run.log.count)-\(run.depth)", text: text, iconName: icon, tone: tone)
        run.log.append(entry)
        if run.log.count > 60 { run.log.removeFirst(run.log.count - 60) }
    }

    static func maxHealth(of run: RunState) -> Int { HeroBuilder.effectiveMaxHealth(for: run) }

    static func clampHealth(_ run: inout RunState) {
        let maxH = maxHealth(of: run)
        run.currentHealth = max(0, min(run.currentHealth, maxH))
    }

    static func combatSeed(for run: RunState, room: RoomInstance) -> UInt64 {
        let rng = SeededRNG(seed: run.seed ^ room.rewardSeed)
        return rng.subSeed(UInt64(run.depth + 1) &* 6151)
    }

    @discardableResult
    static func applyCombatOutcome(_ run: inout RunState, room: RoomInstance, enemy: EnemyDef, report: CombatReport) -> [EngineFeedback] {
        var feedback: [EngineFeedback] = []
        run.currentHealth = report.heroHealthAfter
        if !run.discoveredEnemyIds.contains(enemy.id) {
            run.discoveredEnemyIds.append(enemy.id)
        }
        if report.heroWon {
            run.kills += 1
            switch enemy.tier {
            case .elite: run.elitesSlain += 1
            case .boss: run.bossesSlain += 1
            case .normal: break
            }
            let goldGain = adjustedGold(run, base: room.goldReward)
            if goldGain > 0 {
                run.gold += goldGain
                run.goldEarned += goldGain
                feedback.append(EngineFeedback(text: "+\(goldGain) gold", glyph: "dollarsign.circle.fill", tone: .loot))
            }
            let xp: Int
            switch enemy.tier {
            case .normal: xp = 4 + run.floorIndex
            case .elite: xp = 9 + run.floorIndex * 2
            case .boss: xp = 18 + run.floorIndex * 3
            }
            if grantXP(&run, amount: xp) {
                feedback.append(EngineFeedback(text: "Level \(run.level)!", glyph: "arrow.up.circle.fill", tone: .good))
            }
        }
        decayBuffs(&run)
        clampHealth(&run)
        return feedback
    }

    static func adjustedGold(_ run: RunState, base: Int) -> Int {
        guard base > 0 else { return 0 }
        let relicGold = HeroBuilder.modifiers(for: run).goldFind
        let multiplier = 1.0 + run.goldFind + relicGold
        return max(1, Int(Double(base) * multiplier))
    }

    static func decayBuffs(_ run: inout RunState) {
        if run.pendingBuffFights > 0 {
            run.pendingBuffFights -= 1
            if run.pendingBuffFights <= 0 {
                run.pendingBuff = .empty
            }
        }
        run.pendingEnemyStatuses = []
    }

    @discardableResult
    static func grantXP(_ run: inout RunState, amount: Int) -> Bool {
        run.xp += amount
        var leveled = false
        while run.xp >= run.xpToNext {
            run.xp -= run.xpToNext
            run.level += 1
            run.baseStats.maxHealth += 6
            run.baseStats.attack += 1
            run.xpToNext = xpForLevel(run.level)
            run.currentHealth += 8
            leveled = true
        }
        if leveled { clampHealth(&run) }
        return leveled
    }

    static func advance(_ run: inout RunState) {
        if run.position < run.dungeon.nodes.count {
            run.dungeon.nodes[run.position].cleared = true
        }
        run.position += 1
        run.depth += 1
    }

    static func chooseFork(_ run: inout RunState, side: SwipeDirection) {
        guard run.position < run.dungeon.nodes.count else { return }
        run.dungeon.nodes[run.position].chosenSide = side
    }

    static func isFloorComplete(_ run: RunState) -> Bool {
        run.position >= run.dungeon.nodes.count
    }

    @discardableResult
    static func descend(_ run: inout RunState) -> Bool {
        if run.floorIndex >= run.maxFloor {
            run.outcome = .victorious
            appendLog(&run, text: "You conquer the depths and escape victorious!", icon: "crown.fill", tone: .good)
            return true
        }
        run.floorIndex += 1
        run.maxFloorReached = max(run.maxFloorReached, run.floorIndex)
        let rng = SeededRNG(seed: run.seed ^ UInt64(run.floorIndex &* 40503))
        let floorSeed = rng.subSeed(UInt64(run.floorIndex) &* 7727)
        run.dungeon = DungeonGenerator.generate(floorIndex: run.floorIndex, seed: floorSeed, difficulty: run.difficulty)
        run.position = 0
        let heal = Int(Double(maxHealth(of: run)) * 0.15)
        run.currentHealth = min(maxHealth(of: run), run.currentHealth + heal)
        appendLog(&run, text: "You descend into \(GameContent.floor(run.floorIndex).name).", icon: "arrow.down.circle.fill", tone: .neutral)
        return false
    }

    static func markDeath(_ run: inout RunState, cause: String) {
        run.outcome = .died
        run.causeOfDeath = cause
        run.currentHealth = 0
        appendLog(&run, text: cause, icon: "skull.fill", tone: .danger)
    }

    @discardableResult
    static func applyReward(_ run: inout RunState, option: RewardOption) -> EngineFeedback {
        switch option.kind {
        case .weapon:
            run.equippedWeaponId = option.payloadId
            discoverItem(&run, id: option.payloadId)
            clampHealth(&run)
            return EngineFeedback(text: "Equipped \(option.title)", glyph: "scope", tone: .loot)
        case .relic:
            addRelic(&run, id: option.payloadId)
            return EngineFeedback(text: "Bound \(option.title)", glyph: "circle.hexagongrid.fill", tone: .loot)
        case .potion:
            addPotion(&run, id: option.payloadId)
            return EngineFeedback(text: "Stowed \(option.title)", glyph: "cross.vial.fill", tone: .loot)
        case .skill:
            if !run.skillIds.contains(option.payloadId) { run.skillIds.append(option.payloadId) }
            clampHealth(&run)
            return EngineFeedback(text: "Learned \(option.title)", glyph: "sparkles", tone: .good)
        case .gold:
            let gain = adjustedGold(run, base: option.amount)
            run.gold += gain
            run.goldEarned += gain
            return EngineFeedback(text: "+\(gain) gold", glyph: "dollarsign.circle.fill", tone: .loot)
        case .heal:
            run.currentHealth = min(maxHealth(of: run), run.currentHealth + option.amount)
            return EngineFeedback(text: "Restored \(option.amount) HP", glyph: "heart.fill", tone: .good)
        case .maxHealth:
            run.baseStats.maxHealth += option.amount
            run.currentHealth += option.amount
            clampHealth(&run)
            return EngineFeedback(text: "+\(option.amount) Max HP", glyph: "heart.circle.fill", tone: .good)
        }
    }

    static func addRelic(_ run: inout RunState, id: String) {
        discoverItem(&run, id: id)
        if !run.relicIds.contains(id) {
            if run.relicIds.count >= run.relicSlots, !run.relicIds.isEmpty {
                run.relicIds.removeFirst()
            }
            run.relicIds.append(id)
            run.relicsFound += 1
        }
        clampHealth(&run)
    }

    static func addPotion(_ run: inout RunState, id: String) {
        discoverItem(&run, id: id)
        if run.potionIds.count >= run.potionSlots, !run.potionIds.isEmpty {
            run.potionIds.removeFirst()
        }
        run.potionIds.append(id)
    }

    static func discoverItem(_ run: inout RunState, id: String) {
        if !run.discoveredItemIds.contains(id) { run.discoveredItemIds.append(id) }
    }

    @discardableResult
    static func usePotion(_ run: inout RunState, at index: Int) -> EngineFeedback? {
        guard index >= 0, index < run.potionIds.count, let potion = GameContent.potion(run.potionIds[index]) else { return nil }
        run.potionIds.remove(at: index)
        switch potion.kind {
        case .heal, .greaterHeal:
            run.currentHealth = min(maxHealth(of: run), run.currentHealth + potion.magnitude)
            return EngineFeedback(text: "Restored \(potion.magnitude) HP", glyph: "cross.vial.fill", tone: .good)
        case .cleanse:
            let heal = 18
            run.currentHealth = min(maxHealth(of: run), run.currentHealth + heal)
            run.pendingBuff.selfBuffsAtStart.append(StatusApplication(kind: .regen, stacks: 3))
            run.pendingBuffFights = max(run.pendingBuffFights, 1)
            return EngineFeedback(text: "Cleansed and renewed", glyph: "sparkle.magnifyingglass", tone: .good)
        case .rage:
            run.pendingBuff.flatStats.attack += potion.magnitude * 2
            run.pendingBuffFights = max(run.pendingBuffFights, 2)
            return EngineFeedback(text: "Fury surges (+\(potion.magnitude * 2) ATK)", glyph: "flame.fill", tone: .good)
        case .ironskin:
            run.pendingBuff.flatStats.armor += potion.magnitude
            run.pendingBuffFights = max(run.pendingBuffFights, 2)
            return EngineFeedback(text: "Skin hardens (+\(potion.magnitude) ARM)", glyph: "shield.fill", tone: .good)
        case .swiftness:
            run.pendingBuff.flatStats.speed += potion.magnitude
            run.pendingBuff.dodgeChance += 0.08
            run.pendingBuffFights = max(run.pendingBuffFights, 2)
            return EngineFeedback(text: "Swiftness flows", glyph: "hare.fill", tone: .good)
        case .fortune:
            run.gold += potion.magnitude
            run.goldEarned += potion.magnitude
            return EngineFeedback(text: "+\(potion.magnitude) gold", glyph: "dollarsign.circle.fill", tone: .loot)
        case .emberFlask:
            run.pendingEnemyStatuses.append(StatusApplication(kind: .burn, stacks: potion.magnitude))
            return EngineFeedback(text: "Ember primed for next foe", glyph: "flame.circle.fill", tone: .good)
        case .venomFlask:
            run.pendingEnemyStatuses.append(StatusApplication(kind: .poison, stacks: potion.magnitude))
            return EngineFeedback(text: "Venom primed for next foe", glyph: "drop.circle.fill", tone: .good)
        }
    }

    @discardableResult
    static func dropRelic(_ run: inout RunState, at index: Int) -> Bool {
        guard index >= 0, index < run.relicIds.count else { return false }
        run.relicIds.remove(at: index)
        clampHealth(&run)
        return true
    }

    @discardableResult
    static func buyOffer(_ run: inout RunState, offer: ShopOffer) -> Bool {
        guard run.gold >= offer.price else { return false }
        run.gold -= offer.price
        switch offer.kind {
        case .weapon: run.equippedWeaponId = offer.payloadId; discoverItem(&run, id: offer.payloadId)
        case .relic: addRelic(&run, id: offer.payloadId)
        case .potion: addPotion(&run, id: offer.payloadId)
        case .heal: run.currentHealth = min(maxHealth(of: run), run.currentHealth + offer.amount)
        case .skill, .gold, .maxHealth: break
        }
        clampHealth(&run)
        return true
    }

    static func applyTrap(_ run: inout RunState, room: RoomInstance) -> EngineFeedback {
        let armor = HeroBuilder.profile(for: run).armor
        let damage = max(1, room.trapDamage - armor / 2)
        run.currentHealth -= damage
        if run.currentHealth <= 0 {
            markDeath(&run, cause: "Killed by a dungeon trap.")
        }
        return EngineFeedback(text: "A trap springs for \(damage)!", glyph: "burst.fill", tone: .bad)
    }

    static func restRoom(_ run: inout RunState) -> EngineFeedback {
        let heal = Int(Double(maxHealth(of: run)) * 0.4)
        run.currentHealth = min(maxHealth(of: run), run.currentHealth + heal)
        return EngineFeedback(text: "You rest and recover \(heal) HP", glyph: "tent.fill", tone: .good)
    }

    @discardableResult
    static func retreatHeal(_ run: inout RunState) -> EngineFeedback? {
        guard run.restCharges > 0 else { return nil }
        run.restCharges -= 1
        let heal = Int(Double(maxHealth(of: run)) * 0.3)
        run.currentHealth = min(maxHealth(of: run), run.currentHealth + heal)
        appendLog(&run, text: "You retreat to safety and bind your wounds.", icon: "arrow.uturn.down", tone: .good)
        return EngineFeedback(text: "Rested (+\(heal) HP)", glyph: "arrow.uturn.down.circle.fill", tone: .good)
    }

    static func applyShrine(_ run: inout RunState, accept: Bool, seed: UInt64) -> EngineFeedback {
        guard accept else {
            return EngineFeedback(text: "You pass the shrine by.", glyph: "hand.raised.fill", tone: .neutral)
        }
        let rng = SeededRNG(seed: seed)
        let maxH = maxHealth(of: run)
        let roll = rng.int(0, 4)
        switch roll {
        case 0:
            let rarity = LootService.rollRarity(rng: rng, luck: run.luck + 0.2, floor: run.floorIndex)
            let relic = LootService.relic(rng: rng, rarity: rarity)
            addRelic(&run, id: relic.id)
            let cost = Int(Double(run.currentHealth) * 0.25)
            run.currentHealth = max(1, run.currentHealth - cost)
            return EngineFeedback(text: "The altar grants \(relic.name) for blood.", glyph: "circle.hexagongrid.fill", tone: .loot)
        case 1:
            run.baseStats.attack += 3
            let cost = Int(Double(maxH) * 0.12)
            run.baseStats.maxHealth = max(20, run.baseStats.maxHealth - cost)
            clampHealth(&run)
            return EngineFeedback(text: "Power for vitality: +3 ATK, -\(cost) Max HP.", glyph: "bolt.fill", tone: .neutral)
        case 2:
            run.currentHealth = maxH
            let gold = min(run.gold, rng.int(10, 25))
            run.gold -= gold
            return EngineFeedback(text: "Full healing for \(gold) gold.", glyph: "heart.circle.fill", tone: .good)
        case 3:
            let gain = rng.int(20, 45)
            run.gold += gain
            run.goldEarned += gain
            let dmg = Int(Double(run.currentHealth) * 0.2)
            run.currentHealth = max(1, run.currentHealth - dmg)
            return EngineFeedback(text: "Greed rewarded: +\(gain) gold, -\(dmg) HP.", glyph: "dollarsign.circle.fill", tone: .loot)
        default:
            run.baseStats.armor += 2
            run.baseStats.critChance += 0.04
            return EngineFeedback(text: "The rune blesses you: +2 ARM, +crit.", glyph: "sparkles", tone: .good)
        }
    }
}
