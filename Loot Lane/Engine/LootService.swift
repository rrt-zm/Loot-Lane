import Foundation

enum RewardKind: String, Codable, Hashable {
    case weapon
    case relic
    case potion
    case skill
    case gold
    case heal
    case maxHealth
}

struct RewardOption: Identifiable, Codable, Hashable {
    var id: String
    var kind: RewardKind
    var payloadId: String
    var amount: Int
    var rarity: Rarity
    var title: String
    var subtitle: String
    var glyph: String
    var accentHex: String
}

struct ShopOffer: Identifiable, Codable, Hashable {
    var id: String
    var kind: RewardKind
    var payloadId: String
    var rarity: Rarity
    var title: String
    var subtitle: String
    var glyph: String
    var price: Int
    var amount: Int
}

enum LootService {
    static func rollRarity(rng: SeededRNG, luck: Double, floor: Int) -> Rarity {
        let floorBoost = Double(floor - 1) * 0.04
        let upBias = luck + floorBoost
        let weighted: [(Rarity, Int)] = Rarity.allCases.map { rarity in
            var weight = Double(rarity.weight)
            if rarity.order >= 2 {
                weight *= (1.0 + upBias * Double(rarity.order))
            } else if rarity == .common {
                weight *= max(0.4, 1.0 - upBias)
            }
            return (rarity, max(1, Int(weight * 10)))
        }
        return rng.weightedPick(weighted, weight: { $0.1 })?.0 ?? .common
    }

    static func weapon(rng: SeededRNG, rarity: Rarity) -> WeaponDef {
        pickNear(GameContent.weapons, rarity: rarity, rng: rng) ?? GameContent.weapons[0]
    }

    static func relic(rng: SeededRNG, rarity: Rarity) -> RelicDef {
        pickNear(GameContent.relics, rarity: rarity, rng: rng) ?? GameContent.relics[0]
    }

    static func potion(rng: SeededRNG, rarity: Rarity) -> PotionDef {
        pickNear(GameContent.potions, rarity: rarity, rng: rng) ?? GameContent.potions[0]
    }

    private static func pickNear<T>(_ items: [T], rarity: Rarity, rng: SeededRNG) -> T? where T: RarityRated {
        let exact = items.filter { $0.ratedRarity == rarity }
        if let pick = rng.pick(exact) { return pick }
        let sorted = items.sorted { abs($0.ratedRarity.order - rarity.order) < abs($1.ratedRarity.order - rarity.order) }
        let bestDistance = sorted.first.map { abs($0.ratedRarity.order - rarity.order) } ?? 0
        let candidates = sorted.filter { abs($0.ratedRarity.order - rarity.order) == bestDistance }
        return rng.pick(candidates)
    }

    static func rewardChoices(run: RunState, seed: UInt64, count: Int, allowSkill: Bool) -> [RewardOption] {
        let rng = SeededRNG(seed: seed)
        let luck = run.luck
        var options: [RewardOption] = []
        var usedPayloads: Set<String> = []
        var attempts = 0
        while options.count < count && attempts < 40 {
            attempts += 1
            let roll = rng.int(0, 100)
            if allowSkill && roll < 26, let skill = randomSkill(run: run, rng: rng, exclude: usedPayloads) {
                usedPayloads.insert(skill.id)
                options.append(RewardOption(id: "rw\(options.count)", kind: .skill, payloadId: skill.id, amount: 0, rarity: .rare,
                                            title: skill.name, subtitle: skill.flavor, glyph: "sparkles", accentHex: schoolHex(skill.school)))
            } else if roll < 55 {
                let rarity = rollRarity(rng: rng, luck: luck, floor: run.floorIndex)
                let weapon = weapon(rng: rng, rarity: rarity)
                guard !usedPayloads.contains(weapon.id) else { continue }
                usedPayloads.insert(weapon.id)
                options.append(RewardOption(id: "rw\(options.count)", kind: .weapon, payloadId: weapon.id, amount: 0, rarity: weapon.rarity,
                                            title: weapon.name, subtitle: weapon.flavor, glyph: "scope", accentHex: schoolHex(weapon.school)))
            } else if roll < 82 {
                let rarity = rollRarity(rng: rng, luck: luck, floor: run.floorIndex)
                let relic = relic(rng: rng, rarity: rarity)
                guard !usedPayloads.contains(relic.id) else { continue }
                usedPayloads.insert(relic.id)
                options.append(RewardOption(id: "rw\(options.count)", kind: .relic, payloadId: relic.id, amount: 0, rarity: relic.rarity,
                                            title: relic.name, subtitle: relic.flavor, glyph: "circle.hexagongrid.fill", accentHex: rarityHex(relic.rarity)))
            } else if roll < 94 {
                let potion = potion(rng: rng, rarity: rollRarity(rng: rng, luck: luck, floor: run.floorIndex))
                usedPayloads.insert("potion\(options.count)")
                options.append(RewardOption(id: "rw\(options.count)", kind: .potion, payloadId: potion.id, amount: 0, rarity: potion.rarity,
                                            title: potion.name, subtitle: potion.flavor, glyph: potion.kind.glyph, accentHex: rarityHex(potion.rarity)))
            } else {
                let amount = rng.int(8, 22)
                options.append(RewardOption(id: "rw\(options.count)", kind: .gold, payloadId: "", amount: amount, rarity: .common,
                                            title: "\(amount) Gold", subtitle: "A pouch of dungeon coin.", glyph: "dollarsign.circle.fill", accentHex: "F2B33D"))
            }
        }
        if options.isEmpty {
            options.append(RewardOption(id: "rw0", kind: .heal, payloadId: "", amount: 20, rarity: .common,
                                        title: "Restore 20 HP", subtitle: "A moment to breathe.", glyph: "heart.fill", accentHex: "E0563B"))
        }
        return options
    }

    static func randomSkill(run: RunState, rng: SeededRNG, exclude: Set<String>) -> SkillDef? {
        let owned = Set(run.skillIds)
        let available = GameContent.skills.filter { !owned.contains($0.id) && !exclude.contains($0.id) }
        if available.isEmpty { return nil }
        let signature = GameContent.classDef(run.classId)?.signatureSchool
        let biased = available.flatMap { skill -> [SkillDef] in
            skill.school == signature ? [skill, skill] : [skill]
        }
        return rng.pick(biased)
    }

    static func skillDraft(run: RunState, seed: UInt64, count: Int) -> [SkillDef] {
        let rng = SeededRNG(seed: seed)
        var picks: [SkillDef] = []
        var used: Set<String> = []
        var attempts = 0
        while picks.count < count && attempts < 30 {
            attempts += 1
            if let skill = randomSkill(run: run, rng: rng, exclude: used) {
                used.insert(skill.id)
                picks.append(skill)
            } else {
                break
            }
        }
        return picks
    }

    static func shopOffers(run: RunState, seed: UInt64) -> [ShopOffer] {
        let rng = SeededRNG(seed: seed)
        let luck = run.luck
        var offers: [ShopOffer] = []
        for index in 0..<4 {
            let rarity = rollRarity(rng: rng, luck: luck, floor: run.floorIndex)
            let kindRoll = rng.int(0, 100)
            if kindRoll < 40 {
                let weapon = weapon(rng: rng, rarity: rarity)
                offers.append(ShopOffer(id: "so\(index)", kind: .weapon, payloadId: weapon.id, rarity: weapon.rarity,
                                        title: weapon.name, subtitle: weapon.flavor, glyph: "scope", price: price(for: weapon.rarity, floor: run.floorIndex, rng: rng), amount: 0))
            } else if kindRoll < 75 {
                let relic = relic(rng: rng, rarity: rarity)
                offers.append(ShopOffer(id: "so\(index)", kind: .relic, payloadId: relic.id, rarity: relic.rarity,
                                        title: relic.name, subtitle: relic.flavor, glyph: "circle.hexagongrid.fill", price: price(for: relic.rarity, floor: run.floorIndex, rng: rng), amount: 0))
            } else if kindRoll < 92 {
                let potion = potion(rng: rng, rarity: rarity)
                offers.append(ShopOffer(id: "so\(index)", kind: .potion, payloadId: potion.id, rarity: potion.rarity,
                                        title: potion.name, subtitle: potion.flavor, glyph: potion.kind.glyph, price: price(for: potion.rarity, floor: run.floorIndex, rng: rng), amount: 0))
            } else {
                let heal = rng.int(20, 40)
                offers.append(ShopOffer(id: "so\(index)", kind: .heal, payloadId: "", rarity: .common,
                                        title: "Healer's Tent", subtitle: "Restore \(heal) health.", glyph: "cross.case.fill", price: 12 + heal / 2, amount: heal))
            }
        }
        return offers
    }

    private static func price(for rarity: Rarity, floor: Int, rng: SeededRNG) -> Int {
        let base: Int
        switch rarity {
        case .common: base = 14
        case .uncommon: base = 24
        case .rare: base = 40
        case .epic: base = 64
        case .legendary: base = 95
        }
        let floorBump = (floor - 1) * 4
        return base + floorBump + rng.int(-4, 6)
    }

    static func schoolHex(_ school: DamageSchool) -> String {
        switch school {
        case .physical: return "D9C28A"
        case .fire: return "E0563B"
        case .poison: return "7ED957"
        case .frost: return "6BC6E8"
        case .arcane: return "B06DE6"
        }
    }

    static func rarityHex(_ rarity: Rarity) -> String {
        switch rarity {
        case .common: return "9AA4B2"
        case .uncommon: return "5FCF80"
        case .rare: return "4FA8E0"
        case .epic: return "B06DE6"
        case .legendary: return "F2B33D"
        }
    }
}

protocol RarityRated {
    var ratedRarity: Rarity { get }
}

extension WeaponDef: RarityRated { var ratedRarity: Rarity { rarity } }
extension RelicDef: RarityRated { var ratedRarity: Rarity { rarity } }
extension PotionDef: RarityRated { var ratedRarity: Rarity { rarity } }
