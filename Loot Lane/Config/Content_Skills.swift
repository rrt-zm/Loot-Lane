import Foundation

enum SkillContent {
    static let all: [SkillDef] = {
        var list: [SkillDef] = []
        list.append(SkillDef(id: "s_power_strike", name: "Power Strike", school: .physical,
                             flavor: "Channel everything into one blow.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 4, armor: 0, critChance: 0, critMultiplier: 0, speed: 0))))
        list.append(SkillDef(id: "s_toughen", name: "Toughen Up", school: .physical,
                             flavor: "Brace and endure.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 18, attack: 0, armor: 2, critChance: 0, critMultiplier: 0, speed: 0))))
        list.append(SkillDef(id: "s_keen_eye", name: "Keen Eye", school: .physical,
                             flavor: "Strike where it hurts.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 0, armor: 0, critChance: 0.1, critMultiplier: 0.2, speed: 0))))
        list.append(SkillDef(id: "s_swift_step", name: "Swift Step", school: .physical,
                             flavor: "Move before they do.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 1, armor: 0, critChance: 0, critMultiplier: 0, speed: 3),
                                                  dodgeChance: 0.06)))
        list.append(SkillDef(id: "s_pyromancy", name: "Pyromancy", school: .fire,
                             flavor: "Let it burn.",
                             modifiers: Modifiers(onHitStatuses: [StatusApplication(kind: .burn, stacks: 2)],
                                                  statusPotency: [StatusKind.burn.rawValue: 1],
                                                  schoolAffinity: [DamageSchool.fire.rawValue: 0.12])))
        list.append(SkillDef(id: "s_immolation", name: "Immolation", school: .fire,
                             flavor: "Burns feed on burns.",
                             modifiers: Modifiers(statusPotency: [StatusKind.burn.rawValue: 1], statusDamageBonus: 0.25)))
        list.append(SkillDef(id: "s_toxicology", name: "Toxicology", school: .poison,
                             flavor: "A connoisseur of venoms.",
                             modifiers: Modifiers(onHitStatuses: [StatusApplication(kind: .poison, stacks: 2)],
                                                  statusPotency: [StatusKind.poison.rawValue: 2])))
        list.append(SkillDef(id: "s_creeping_death", name: "Creeping Death", school: .poison,
                             flavor: "Patience is lethal.",
                             modifiers: Modifiers(statusDamageBonus: 0.3, schoolAffinity: [DamageSchool.poison.rawValue: 0.1])))
        list.append(SkillDef(id: "s_frostbite", name: "Frostbite", school: .frost,
                             flavor: "Slow them to a halt.",
                             modifiers: Modifiers(onHitStatuses: [StatusApplication(kind: .freeze, stacks: 1)],
                                                  statusPotency: [StatusKind.freeze.rawValue: 1])))
        list.append(SkillDef(id: "s_glacial_armor", name: "Glacial Armor", school: .frost,
                             flavor: "Ice that shields and bites.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 10, attack: 0, armor: 3, critChance: 0, critMultiplier: 0, speed: 0),
                                                  thornsPercent: 0.15)))
        list.append(SkillDef(id: "s_arcane_mind", name: "Arcane Mind", school: .arcane,
                             flavor: "Knowledge is a weapon.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 5, armor: 0, critChance: 0.05, critMultiplier: 0.15, speed: 1),
                                                  schoolAffinity: [DamageSchool.arcane.rawValue: 0.15])))
        list.append(SkillDef(id: "s_blood_pact", name: "Blood Pact", school: .arcane,
                             flavor: "Power for a price.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: -8, attack: 7, armor: 0, critChance: 0.06, critMultiplier: 0.2, speed: 0),
                                                  lifestealPercent: 0.1)))
        list.append(SkillDef(id: "s_vampirism", name: "Vampirism", school: .physical,
                             flavor: "Their wounds heal you.",
                             modifiers: Modifiers(lifestealPercent: 0.18)))
        list.append(SkillDef(id: "s_executioner", name: "Cull the Weak", school: .physical,
                             flavor: "Finish what you start.",
                             modifiers: Modifiers(executeThreshold: 0.15, onKillHeal: 4)))
        list.append(SkillDef(id: "s_berserk", name: "Berserk", school: .physical,
                             flavor: "Trade defense for fury.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 0, attack: 9, armor: -2, critChance: 0.05, critMultiplier: 0.2, speed: 1))))
        list.append(SkillDef(id: "s_fortify", name: "Fortify", school: .physical,
                             flavor: "An unbreakable stance.",
                             modifiers: Modifiers(flatStats: StatBlock(maxHealth: 26, attack: 0, armor: 4, critChance: 0, critMultiplier: 0, speed: -1),
                                                  damageReductionPercent: 0.08)))
        return list
    }()
}
