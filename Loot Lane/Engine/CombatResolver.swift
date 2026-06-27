import Foundation

enum CombatSide: String, Codable, Hashable {
    case hero
    case enemy
}

enum CombatEventKind: String, Codable, Hashable {
    case start
    case strike
    case crit
    case dodge
    case statusApply
    case statusTick
    case heal
    case thorns
    case execute
    case enemyDown
    case heroDown
}

struct CombatEvent: Identifiable, Codable, Hashable {
    var id: Int
    var kind: CombatEventKind
    var source: CombatSide
    var amount: Int
    var status: StatusKind?
    var heroHealth: Int
    var enemyHealth: Int
    var text: String
}

struct CombatReport: Codable, Hashable {
    var events: [CombatEvent]
    var heroWon: Bool
    var heroHealthStart: Int
    var heroHealthAfter: Int
    var heroMaxHealth: Int
    var enemyHealthStart: Int
    var enemyName: String
    var enemyGlyph: String
    var enemySchool: DamageSchool
    var damageDealt: Int
    var damageTaken: Int
    var lethalByLifesteal: Bool
    var tookNoDamage: Bool
}

private final class Combatant {
    var health: Int
    var maxHealth: Int
    var attack: Int
    var armor: Int
    var speed: Int
    var critChance: Double
    var critMultiplier: Double
    var school: DamageSchool
    var statuses: [StatusKind: Int]
    var modifiers: Modifiers

    init(health: Int, maxHealth: Int, attack: Int, armor: Int, speed: Int, critChance: Double,
         critMultiplier: Double, school: DamageSchool, statuses: [StatusKind: Int], modifiers: Modifiers) {
        self.health = health
        self.maxHealth = maxHealth
        self.attack = attack
        self.armor = armor
        self.speed = speed
        self.critChance = critChance
        self.critMultiplier = critMultiplier
        self.school = school
        self.statuses = statuses
        self.modifiers = modifiers
    }

    func statusDamageMultiplier() -> Double {
        1.0 + modifiers.statusDamageBonus
    }
}

enum CombatResolver {
    static func enemyStats(_ def: EnemyDef, floorIndex: Int, difficulty: GameDifficulty, extraScale: Double = 0) -> StatBlock {
        let depthScale = 1.0 + Double(max(0, floorIndex - def.floorMin)) * 0.08
        let diff = difficulty.enemyScale + extraScale
        let scale = depthScale * diff
        let base = def.baseStats
        return StatBlock(
            maxHealth: Int(Double(base.maxHealth) * scale),
            attack: Int(Double(base.attack) * (0.85 + 0.15 * scale)),
            armor: base.armor,
            critChance: base.critChance,
            critMultiplier: base.critMultiplier,
            speed: base.speed
        )
    }

    static func resolve(run: RunState, enemy: EnemyDef, seed: UInt64) -> CombatReport {
        let rng = SeededRNG(seed: seed)
        let profile = foldedProfile(for: run)
        let enemyScaled = enemyStats(enemy, floorIndex: run.floorIndex, difficulty: run.difficulty, extraScale: run.enemyScaleBonus)

        let hero = Combatant(
            health: min(run.currentHealth, profile.maxHealth),
            maxHealth: profile.maxHealth,
            attack: profile.attack,
            armor: profile.armor,
            speed: profile.speed,
            critChance: profile.critChance,
            critMultiplier: profile.critMultiplier,
            school: profile.school,
            statuses: [:],
            modifiers: profile.modifiers
        )
        let foe = Combatant(
            health: enemyScaled.maxHealth,
            maxHealth: enemyScaled.maxHealth,
            attack: enemyScaled.attack,
            armor: enemyScaled.armor,
            speed: enemyScaled.speed,
            critChance: enemyScaled.critChance,
            critMultiplier: enemyScaled.critMultiplier,
            school: enemy.school,
            statuses: [:],
            modifiers: .empty
        )

        var events: [CombatEvent] = []
        var eventId = 0
        var damageDealt = 0
        var damageTaken = 0
        var lethalByLifesteal = false
        let heroStart = hero.health

        func record(_ kind: CombatEventKind, _ source: CombatSide, amount: Int = 0, status: StatusKind? = nil, text: String) {
            events.append(CombatEvent(id: eventId, kind: kind, source: source, amount: amount, status: status,
                                      heroHealth: max(0, hero.health), enemyHealth: max(0, foe.health), text: text))
            eventId += 1
        }

        record(.start, .hero, text: "You face the \(enemy.name).")

        for buff in profile.modifiers.selfBuffsAtStart {
            hero.statuses[buff.kind, default: 0] += buff.stacks
            record(.statusApply, .hero, amount: buff.stacks, status: buff.kind, text: "You steel yourself with \(buff.kind.title).")
        }
        for thrown in run.pendingEnemyStatuses {
            foe.statuses[thrown.kind, default: 0] += thrown.stacks
            record(.statusApply, .enemy, amount: thrown.stacks, status: thrown.kind, text: "A hurled flask coats the foe in \(thrown.kind.title).")
        }

        var round = 0
        let maxRounds = 60

        while hero.health > 0 && foe.health > 0 && round < maxRounds {
            round += 1
            let heroFirst = hero.speed >= foe.speed

            if heroFirst {
                heroAttack(rng: rng, attacker: hero, defender: foe, profile: profile, damageOut: &damageDealt, lethalSteal: &lethalByLifesteal, record: record)
                if foe.health <= 0 { break }
                enemyAttack(rng: rng, attacker: foe, defender: hero, enemy: enemy, damageIn: &damageTaken, record: record)
            } else {
                enemyAttack(rng: rng, attacker: foe, defender: hero, enemy: enemy, damageIn: &damageTaken, record: record)
                if hero.health <= 0 { break }
                heroAttack(rng: rng, attacker: hero, defender: foe, profile: profile, damageOut: &damageDealt, lethalSteal: &lethalByLifesteal, record: record)
            }

            if hero.health <= 0 || foe.health <= 0 { break }

            tickStatuses(side: .enemy, target: foe, attackerStatusMult: hero.statusDamageMultiplier(), record: record)
            if foe.health <= 0 { break }
            tickStatuses(side: .hero, target: hero, attackerStatusMult: 1.0, record: record)
            if hero.health <= 0 { break }
        }

        let heroWon = hero.health > 0 && foe.health <= 0
        if heroWon {
            if profile.modifiers.onKillHeal > 0 {
                hero.health = min(hero.maxHealth, hero.health + profile.modifiers.onKillHeal)
                record(.heal, .hero, amount: profile.modifiers.onKillHeal, text: "The kill restores \(profile.modifiers.onKillHeal) health.")
            }
            record(.enemyDown, .enemy, text: "The \(enemy.name) falls.")
        } else if hero.health <= 0 {
            record(.heroDown, .hero, text: "You are slain by the \(enemy.name).")
        }

        return CombatReport(
            events: events,
            heroWon: heroWon,
            heroHealthStart: heroStart,
            heroHealthAfter: max(0, hero.health),
            heroMaxHealth: hero.maxHealth,
            enemyHealthStart: foe.maxHealth,
            enemyName: enemy.name,
            enemyGlyph: enemy.glyph,
            enemySchool: enemy.school,
            damageDealt: damageDealt,
            damageTaken: damageTaken,
            lethalByLifesteal: heroWon && lethalByLifesteal,
            tookNoDamage: heroWon && damageTaken == 0
        )
    }

    private static func heroAttack(rng: SeededRNG, attacker: Combatant, defender: Combatant, profile: HeroProfile,
                                   damageOut: inout Int, lethalSteal: inout Bool, record: (CombatEventKind, CombatSide, Int, StatusKind?, String) -> Void) {
        let strikes = 1 + profile.modifiers.extraStrikes
        for _ in 0..<strikes {
            if defender.health <= 0 { return }
            if defender.modifiers.dodgeChance > 0 && rng.chance(defender.modifiers.dodgeChance) {
                record(.dodge, .enemy, 0, nil, "The foe slips aside.")
                continue
            }
            let frozenPenalty = penaltyFor(.freeze, in: attacker.statuses)
            let weakenPenalty = penaltyFor(.weaken, in: attacker.statuses)
            let enrageBonus = bonusFor(.enrage, in: attacker.statuses)
            var raw = Double(attacker.attack) * (0.9 + rng.double01() * 0.2)
            raw *= (1.0 - frozenPenalty) * (1.0 - weakenPenalty) * (1.0 + enrageBonus)
            let affinity = profile.modifiers.schoolAffinity[attacker.school.rawValue] ?? 0
            raw *= (1.0 + affinity)
            var isCrit = false
            if rng.chance(attacker.critChance) {
                raw *= attacker.critMultiplier
                isCrit = true
            }
            var damage = max(1, Int(raw) - defender.armor)
            if profile.modifiers.executeThreshold > 0 {
                let threshold = Int(Double(defender.maxHealth) * profile.modifiers.executeThreshold)
                if defender.health - damage <= threshold && defender.health - damage > 0 {
                    record(.execute, .hero, defender.health, nil, "Execution! The wound is mortal.")
                    damage = defender.health
                }
            }
            damage = min(damage, defender.health)
            defender.health -= damage
            damageOut += damage
            record(isCrit ? .crit : .strike, .hero, damage, nil, isCrit ? "Critical strike for \(damage)!" : "You strike for \(damage).")

            if profile.modifiers.lifestealPercent > 0 {
                let healed = max(1, Int(Double(damage) * profile.modifiers.lifestealPercent))
                let before = attacker.health
                attacker.health = min(attacker.maxHealth, attacker.health + healed)
                if attacker.health > before {
                    record(.heal, .hero, attacker.health - before, nil, "Lifesteal mends \(attacker.health - before).")
                }
                if defender.health <= 0 { lethalSteal = true }
            }

            applyOnHit(profile.modifiers.onHitStatuses, potency: profile.modifiers.statusPotency, to: defender, record: record)
            if isCrit {
                applyOnHit(profile.modifiers.onCritStatuses, potency: profile.modifiers.statusPotency, to: defender, record: record)
            }
            if defender.health <= 0 { return }
        }
    }

    private static func enemyAttack(rng: SeededRNG, attacker: Combatant, defender: Combatant, enemy: EnemyDef,
                                    damageIn: inout Int, record: (CombatEventKind, CombatSide, Int, StatusKind?, String) -> Void) {
        if defender.modifiers.dodgeChance > 0 && rng.chance(defender.modifiers.dodgeChance) {
            record(.dodge, .hero, 0, nil, "You dodge the blow.")
            return
        }
        let frozenPenalty = penaltyFor(.freeze, in: attacker.statuses)
        let weakenPenalty = penaltyFor(.weaken, in: attacker.statuses)
        var raw = Double(attacker.attack) * (0.9 + rng.double01() * 0.2)
        raw *= (1.0 - frozenPenalty) * (1.0 - weakenPenalty)
        var isCrit = false
        if rng.chance(attacker.critChance) {
            raw *= attacker.critMultiplier
            isCrit = true
        }
        let reduction = defender.modifiers.damageReductionPercent
        raw *= (1.0 - reduction)
        let damage = max(1, Int(raw) - defender.armor)
        let applied = min(damage, defender.health)
        defender.health -= applied
        damageIn += applied
        record(isCrit ? .crit : .strike, .enemy, applied, nil, isCrit ? "The foe crits you for \(applied)!" : "The foe hits you for \(applied).")

        if let onHit = enemy.onHitStatus {
            defender.statuses[onHit.kind, default: 0] += onHit.stacks
            record(.statusApply, .enemy, onHit.stacks, onHit.kind, "You suffer \(onHit.kind.title).")
        }

        if defender.modifiers.thornsPercent > 0 {
            let thorns = max(1, Int(Double(applied) * defender.modifiers.thornsPercent))
            let dealt = min(thorns, attacker.health)
            attacker.health -= dealt
            record(.thorns, .hero, dealt, nil, "Thorns bite back for \(dealt).")
        }
    }

    private static func applyOnHit(_ statuses: [StatusApplication], potency: [String: Int], to target: Combatant,
                                   record: (CombatEventKind, CombatSide, Int, StatusKind?, String) -> Void) {
        for status in statuses {
            let bonus = potency[status.kind.rawValue] ?? 0
            let total = status.stacks + bonus
            target.statuses[status.kind, default: 0] += total
            record(.statusApply, .hero, total, status.kind, "You inflict \(status.kind.title) (\(total)).")
        }
    }

    private static func tickStatuses(side: CombatSide, target: Combatant, attackerStatusMult: Double,
                                     record: (CombatEventKind, CombatSide, Int, StatusKind?, String) -> Void) {
        let burn = target.statuses[.burn] ?? 0
        if burn > 0 {
            let dmg = max(1, Int(Double(burn) * 1.0 * attackerStatusMult))
            target.health -= dmg
            record(.statusTick, side, dmg, .burn, "Burn sears for \(dmg).")
            target.statuses[.burn] = burn - 1
        }
        let poison = target.statuses[.poison] ?? 0
        if poison > 0 {
            let dmg = max(1, Int(Double(poison) * 1.2 * attackerStatusMult))
            target.health -= dmg
            record(.statusTick, side, dmg, .poison, "Poison gnaws for \(dmg).")
            target.statuses[.poison] = poison - 1
        }
        let bleed = target.statuses[.bleed] ?? 0
        if bleed > 0 {
            let dmg = max(1, Int(Double(bleed) * 1.5 * attackerStatusMult))
            target.health -= dmg
            record(.statusTick, side, dmg, .bleed, "Bleeding wounds cost \(dmg).")
            target.statuses[.bleed] = bleed - 1
        }
        if let freeze = target.statuses[.freeze], freeze > 0 { target.statuses[.freeze] = freeze - 1 }
        if let weaken = target.statuses[.weaken], weaken > 0 { target.statuses[.weaken] = weaken - 1 }
        if let enrage = target.statuses[.enrage], enrage > 0 { target.statuses[.enrage] = enrage - 1 }
        let regen = target.statuses[.regen] ?? 0
        if regen > 0 {
            let heal = min(target.maxHealth - target.health, regen * 3)
            if heal > 0 {
                target.health += heal
                record(.heal, side, heal, .regen, "Regeneration restores \(heal).")
            }
            target.statuses[.regen] = regen - 1
        }
    }

    private static func penaltyFor(_ kind: StatusKind, in statuses: [StatusKind: Int]) -> Double {
        let stacks = statuses[kind] ?? 0
        return min(0.5, Double(stacks) * 0.12)
    }

    private static func bonusFor(_ kind: StatusKind, in statuses: [StatusKind: Int]) -> Double {
        let stacks = statuses[kind] ?? 0
        return Double(stacks) * 0.12
    }

    static func foldedProfile(for run: RunState) -> HeroProfile {
        var profile = HeroBuilder.profile(for: run)
        if run.pendingBuffFights > 0 {
            let combined = profile.modifiers + run.pendingBuff
            profile = HeroProfile(
                maxHealth: max(1, combined.flatStats.maxHealth),
                attack: max(1, combined.flatStats.attack),
                armor: max(0, combined.flatStats.armor),
                critChance: min(0.95, max(0, combined.flatStats.critChance)),
                critMultiplier: max(1.2, combined.flatStats.critMultiplier),
                speed: combined.flatStats.speed,
                modifiers: combined,
                school: profile.school,
                buildTags: profile.buildTags
            )
        }
        return profile
    }
}
