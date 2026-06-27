import Foundation

enum GameContent {
    static let weapons = WeaponContent.all
    static let potions = PotionContent.all
    static let relics = RelicContent.all
    static let skills = SkillContent.all
    static let classes = ClassContent.all
    static let enemies = EnemyContent.all
    static let floors = FloorContent.all
    static let upgrades = MetaContent.upgrades
    static let quests = MetaContent.quests
    static let achievements = MetaContent.achievements

    static let weaponsById: [String: WeaponDef] = Dictionary(uniqueKeysWithValues: weapons.map { ($0.id, $0) })
    static let potionsById: [String: PotionDef] = Dictionary(uniqueKeysWithValues: potions.map { ($0.id, $0) })
    static let relicsById: [String: RelicDef] = Dictionary(uniqueKeysWithValues: relics.map { ($0.id, $0) })
    static let skillsById: [String: SkillDef] = Dictionary(uniqueKeysWithValues: skills.map { ($0.id, $0) })
    static let classesById: [String: ClassDef] = Dictionary(uniqueKeysWithValues: classes.map { ($0.id, $0) })
    static let enemiesById: [String: EnemyDef] = Dictionary(uniqueKeysWithValues: enemies.map { ($0.id, $0) })
    static let upgradesById: [String: MetaUpgradeDef] = Dictionary(uniqueKeysWithValues: upgrades.map { ($0.id, $0) })

    static func weapon(_ id: String) -> WeaponDef? { weaponsById[id] }
    static func potion(_ id: String) -> PotionDef? { potionsById[id] }
    static func relic(_ id: String) -> RelicDef? { relicsById[id] }
    static func skill(_ id: String) -> SkillDef? { skillsById[id] }
    static func classDef(_ id: String) -> ClassDef? { classesById[id] }
    static func enemy(_ id: String) -> EnemyDef? { enemiesById[id] }

    static func floor(_ index: Int) -> FloorDef {
        let clamped = max(1, min(index, floors.count))
        return floors[clamped - 1]
    }

    static var maxFloorIndex: Int { floors.count }

    static func rarity(of category: ItemCategory, id: String) -> Rarity {
        switch category {
        case .weapon: return weapon(id)?.rarity ?? .common
        case .potion: return potion(id)?.rarity ?? .common
        case .relic: return relic(id)?.rarity ?? .common
        }
    }

    static func displayName(of category: ItemCategory, id: String) -> String {
        switch category {
        case .weapon: return weapon(id)?.name ?? "Unknown"
        case .potion: return potion(id)?.name ?? "Unknown"
        case .relic: return relic(id)?.name ?? "Unknown"
        }
    }
}
