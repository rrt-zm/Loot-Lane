import Foundation

enum EnemyContent {
    static let all: [EnemyDef] = normals + elites + bosses

    private static let normals: [EnemyDef] = {
        var list: [EnemyDef] = []
        list.append(EnemyDef(id: "e_skeleton", name: "Rattling Skeleton", archetype: .skirmisher, school: .physical,
                             baseStats: StatBlock(maxHealth: 30, attack: 7, armor: 1, critChance: 0.04, critMultiplier: 1.4, speed: 5),
                             onHitStatus: nil, tier: .normal, floorMin: 1, floorMax: 2, glyph: "figure.walk",
                             flavor: "Held together by old spite."))
        list.append(EnemyDef(id: "e_giant_rat", name: "Crypt Rat", archetype: .swarm, school: .poison,
                             baseStats: StatBlock(maxHealth: 24, attack: 6, armor: 0, critChance: 0.03, critMultiplier: 1.3, speed: 7),
                             onHitStatus: StatusApplication(kind: .poison, stacks: 1), tier: .normal, floorMin: 1, floorMax: 2, glyph: "ant.fill",
                             flavor: "Where there is one, there are forty."))
        list.append(EnemyDef(id: "e_zombie", name: "Shambling Dead", archetype: .brute, school: .physical,
                             baseStats: StatBlock(maxHealth: 40, attack: 8, armor: 1, critChance: 0.02, critMultiplier: 1.3, speed: 2),
                             onHitStatus: nil, tier: .normal, floorMin: 1, floorMax: 3, glyph: "figure.stand",
                             flavor: "Slow, but it never tires."))
        list.append(EnemyDef(id: "e_bat", name: "Cave Shrieker", archetype: .skirmisher, school: .frost,
                             baseStats: StatBlock(maxHealth: 26, attack: 7, armor: 0, critChance: 0.08, critMultiplier: 1.5, speed: 9),
                             onHitStatus: nil, tier: .normal, floorMin: 1, floorMax: 3, glyph: "bird.fill",
                             flavor: "A scream, then teeth."))
        list.append(EnemyDef(id: "e_drowned", name: "Drowned Thrall", archetype: .brute, school: .frost,
                             baseStats: StatBlock(maxHealth: 50, attack: 10, armor: 2, critChance: 0.03, critMultiplier: 1.4, speed: 3),
                             onHitStatus: StatusApplication(kind: .freeze, stacks: 1), tier: .normal, floorMin: 2, floorMax: 4, glyph: "drop.fill",
                             flavor: "Lungs full of black water."))
        list.append(EnemyDef(id: "e_cultist", name: "Hooded Cultist", archetype: .caster, school: .arcane,
                             baseStats: StatBlock(maxHealth: 44, attack: 12, armor: 0, critChance: 0.06, critMultiplier: 1.5, speed: 6),
                             onHitStatus: StatusApplication(kind: .weaken, stacks: 1), tier: .normal, floorMin: 2, floorMax: 4, glyph: "person.fill",
                             flavor: "Chanting names best left unsaid."))
        list.append(EnemyDef(id: "e_imp", name: "Ember Imp", archetype: .caster, school: .fire,
                             baseStats: StatBlock(maxHealth: 48, attack: 13, armor: 0, critChance: 0.07, critMultiplier: 1.5, speed: 7),
                             onHitStatus: StatusApplication(kind: .burn, stacks: 2), tier: .normal, floorMin: 3, floorMax: 5, glyph: "flame.fill",
                             flavor: "Cackles as it kindles."))
        list.append(EnemyDef(id: "e_golem", name: "Stone Sentinel", archetype: .warden, school: .physical,
                             baseStats: StatBlock(maxHealth: 78, attack: 12, armor: 5, critChance: 0.02, critMultiplier: 1.3, speed: 2),
                             onHitStatus: nil, tier: .normal, floorMin: 3, floorMax: 5, glyph: "cube.fill",
                             flavor: "Patient as the mountain it was carved from."))
        list.append(EnemyDef(id: "e_spore", name: "Sporebound Husk", archetype: .swarm, school: .poison,
                             baseStats: StatBlock(maxHealth: 60, attack: 11, armor: 1, critChance: 0.03, critMultiplier: 1.4, speed: 5),
                             onHitStatus: StatusApplication(kind: .poison, stacks: 3), tier: .normal, floorMin: 4, floorMax: 6, glyph: "leaf.fill",
                             flavor: "It bursts into a choking cloud."))
        list.append(EnemyDef(id: "e_wraith", name: "Frost Wraith", archetype: .caster, school: .frost,
                             baseStats: StatBlock(maxHealth: 70, attack: 15, armor: 1, critChance: 0.08, critMultiplier: 1.6, speed: 7),
                             onHitStatus: StatusApplication(kind: .freeze, stacks: 2), tier: .normal, floorMin: 5, floorMax: 7, glyph: "wind",
                             flavor: "A grudge that outlived its body."))
        list.append(EnemyDef(id: "e_revenant", name: "Arcane Revenant", archetype: .brute, school: .arcane,
                             baseStats: StatBlock(maxHealth: 96, attack: 17, armor: 3, critChance: 0.06, critMultiplier: 1.5, speed: 5),
                             onHitStatus: StatusApplication(kind: .weaken, stacks: 2), tier: .normal, floorMin: 6, floorMax: 7, glyph: "sparkles",
                             flavor: "Bound to the throne it cannot leave."))
        return list
    }()

    private static let elites: [EnemyDef] = {
        var list: [EnemyDef] = []
        list.append(EnemyDef(id: "el_bonelord", name: "Bone Lord", archetype: .champion, school: .physical,
                             baseStats: StatBlock(maxHealth: 70, attack: 12, armor: 3, critChance: 0.08, critMultiplier: 1.6, speed: 5),
                             onHitStatus: StatusApplication(kind: .bleed, stacks: 2), tier: .elite, floorMin: 1, floorMax: 3, glyph: "crown.fill",
                             flavor: "Commands the lesser dead."))
        list.append(EnemyDef(id: "el_tidecaller", name: "Tide Caller", archetype: .champion, school: .frost,
                             baseStats: StatBlock(maxHealth: 96, attack: 15, armor: 3, critChance: 0.06, critMultiplier: 1.6, speed: 6),
                             onHitStatus: StatusApplication(kind: .freeze, stacks: 2), tier: .elite, floorMin: 2, floorMax: 4, glyph: "drop.circle.fill",
                             flavor: "The depths answer its call."))
        list.append(EnemyDef(id: "el_emberknight", name: "Ember Knight", archetype: .champion, school: .fire,
                             baseStats: StatBlock(maxHealth: 120, attack: 18, armor: 4, critChance: 0.07, critMultiplier: 1.6, speed: 5),
                             onHitStatus: StatusApplication(kind: .burn, stacks: 3), tier: .elite, floorMin: 3, floorMax: 5, glyph: "flame.circle.fill",
                             flavor: "Armor glowing with trapped fire."))
        list.append(EnemyDef(id: "el_myconid", name: "Myconid Elder", archetype: .champion, school: .poison,
                             baseStats: StatBlock(maxHealth: 150, attack: 19, armor: 4, critChance: 0.05, critMultiplier: 1.5, speed: 5),
                             onHitStatus: StatusApplication(kind: .poison, stacks: 4), tier: .elite, floorMin: 4, floorMax: 6, glyph: "leaf.circle.fill",
                             flavor: "Ancient, sporing, and furious."))
        list.append(EnemyDef(id: "el_archon", name: "Frozen Archon", archetype: .champion, school: .frost,
                             baseStats: StatBlock(maxHealth: 180, attack: 22, armor: 5, critChance: 0.07, critMultiplier: 1.7, speed: 6),
                             onHitStatus: StatusApplication(kind: .freeze, stacks: 3), tier: .elite, floorMin: 5, floorMax: 7, glyph: "snowflake.circle.fill",
                             flavor: "A judge carved from glacier ice."))
        return list
    }()

    private static let bosses: [EnemyDef] = {
        var list: [EnemyDef] = []
        list.append(EnemyDef(id: "b_gravewarden", name: "The Gravewarden", archetype: .overlord, school: .physical,
                             baseStats: StatBlock(maxHealth: 130, attack: 14, armor: 4, critChance: 0.06, critMultiplier: 1.6, speed: 4),
                             onHitStatus: StatusApplication(kind: .bleed, stacks: 2), tier: .boss, floorMin: 1, floorMax: 1, glyph: "skull.fill",
                             flavor: "Keeper of the first gate."))
        list.append(EnemyDef(id: "b_leviathan", name: "Drowned Leviathan", archetype: .overlord, school: .frost,
                             baseStats: StatBlock(maxHealth: 180, attack: 17, armor: 4, critChance: 0.06, critMultiplier: 1.6, speed: 4),
                             onHitStatus: StatusApplication(kind: .freeze, stacks: 2), tier: .boss, floorMin: 2, floorMax: 2, glyph: "fish.fill",
                             flavor: "It surfaced for you alone."))
        list.append(EnemyDef(id: "b_infernarch", name: "The Infernarch", archetype: .overlord, school: .fire,
                             baseStats: StatBlock(maxHealth: 240, attack: 20, armor: 5, critChance: 0.07, critMultiplier: 1.7, speed: 5),
                             onHitStatus: StatusApplication(kind: .burn, stacks: 4), tier: .boss, floorMin: 3, floorMax: 3, glyph: "flame.fill",
                             flavor: "A warlord wearing a crown of coals."))
        list.append(EnemyDef(id: "b_rotmother", name: "The Rot Mother", archetype: .overlord, school: .poison,
                             baseStats: StatBlock(maxHealth: 300, attack: 22, armor: 5, critChance: 0.06, critMultiplier: 1.6, speed: 5),
                             onHitStatus: StatusApplication(kind: .poison, stacks: 5), tier: .boss, floorMin: 4, floorMax: 4, glyph: "ant.circle.fill",
                             flavor: "She births the fungal deep."))
        list.append(EnemyDef(id: "b_glacierking", name: "The Glacier King", archetype: .overlord, school: .frost,
                             baseStats: StatBlock(maxHealth: 360, attack: 25, armor: 6, critChance: 0.07, critMultiplier: 1.7, speed: 5),
                             onHitStatus: StatusApplication(kind: .freeze, stacks: 3), tier: .boss, floorMin: 5, floorMax: 5, glyph: "snowflake",
                             flavor: "His throne is the heart of winter."))
        list.append(EnemyDef(id: "b_archmage", name: "Archmage Vyrr", archetype: .overlord, school: .arcane,
                             baseStats: StatBlock(maxHealth: 420, attack: 28, armor: 6, critChance: 0.08, critMultiplier: 1.8, speed: 6),
                             onHitStatus: StatusApplication(kind: .weaken, stacks: 3), tier: .boss, floorMin: 6, floorMax: 6, glyph: "sparkles",
                             flavor: "Master of the Arcane Sanctum."))
        list.append(EnemyDef(id: "b_ashsovereign", name: "The Ash Sovereign", archetype: .overlord, school: .fire,
                             baseStats: StatBlock(maxHealth: 520, attack: 32, armor: 7, critChance: 0.09, critMultiplier: 1.9, speed: 6),
                             onHitStatus: StatusApplication(kind: .burn, stacks: 5), tier: .boss, floorMin: 7, floorMax: 7, glyph: "crown.fill",
                             flavor: "The final tyrant of the lane."))
        return list
    }()
}
