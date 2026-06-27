import Foundation

enum DungeonGenerator {
    static func generate(floorIndex: Int, seed: UInt64, difficulty: GameDifficulty) -> DungeonLayout {
        let floor = GameContent.floor(floorIndex)
        let rng = SeededRNG(seed: seed)
        let length = rng.int(floor.minRooms, floor.maxRooms)
        let bodyCount = max(4, length - 1)

        var kinds = [RoomKind](repeating: .combat, count: bodyCount)
        var reserved = Set<Int>()

        func freeSlot(in range: Range<Int>) -> Int? {
            let candidates = Array(range).filter { !reserved.contains($0) }
            guard let pick = rng.pick(candidates) else { return nil }
            reserved.insert(pick)
            return pick
        }

        let secondHalf = (bodyCount / 2)..<bodyCount
        let fullRange = 1..<bodyCount

        if let restSlot = freeSlot(in: secondHalf) { kinds[restSlot] = .rest }
        if bodyCount > 9, let restSlot2 = freeSlot(in: 1..<(bodyCount / 2)) { kinds[restSlot2] = .rest }
        if let shopSlot = freeSlot(in: fullRange) { kinds[shopSlot] = .shop }

        let treasureCount = rng.int(1, 2)
        for _ in 0..<treasureCount { if let s = freeSlot(in: fullRange) { kinds[s] = .treasure } }
        let shrineCount = rng.int(1, 2)
        for _ in 0..<shrineCount { if let s = freeSlot(in: fullRange) { kinds[s] = .shrine } }
        let trapCount = rng.int(1, 2)
        for _ in 0..<trapCount { if let s = freeSlot(in: fullRange) { kinds[s] = .trap } }

        let eliteCount = floorIndex >= 3 ? 2 : 1
        for _ in 0..<eliteCount { if let s = freeSlot(in: fullRange) { kinds[s] = .elite } }

        let forkCount = min(3, max(2, bodyCount / 4))
        var forkSlots: [Int] = []
        for _ in 0..<forkCount {
            if let s = freeSlot(in: 1..<bodyCount) {
                kinds[s] = .fork
                forkSlots.append(s)
            }
        }

        kinds[0] = .combat

        var nodes: [LaneNode] = []
        for index in 0..<bodyCount {
            let kind = kinds[index]
            let nodeSeed = rng.subSeed(UInt64(index + 1) &* 7919)
            if kind == .fork {
                let node = makeForkNode(index: index, floor: floor, floorIndex: floorIndex, rng: rng, nodeSeed: nodeSeed)
                nodes.append(node)
            } else {
                let room = makeRoom(kind: kind, index: index, floor: floor, floorIndex: floorIndex, rng: rng, nodeSeed: nodeSeed, risk: .neutral, side: nil)
                nodes.append(LaneNode(id: "n\(index)", index: index, isFork: false, main: room, left: nil, right: nil, chosenSide: nil, cleared: false))
            }
        }

        let bossSeed = rng.subSeed(99173)
        var bossRoom = RoomInstance(id: "boss", kind: .boss, enemyId: floor.bossId,
                                    goldReward: rng.int(30, 50) + floorIndex * 6, rewardSeed: bossSeed, risk: .risky,
                                    label: "Floor Boss")
        bossRoom.resolved = false
        nodes.append(LaneNode(id: "n\(bodyCount)", index: bodyCount, isFork: false, main: bossRoom, left: nil, right: nil, chosenSide: nil, cleared: false))

        return DungeonLayout(floorIndex: floorIndex, nodes: nodes, bossNodeIndex: bodyCount)
    }

    private static func makeForkNode(index: Int, floor: FloorDef, floorIndex: Int, rng: SeededRNG, nodeSeed: UInt64) -> LaneNode {
        let safeKindRoll = rng.int(0, 2)
        let safeKind: RoomKind = safeKindRoll == 0 ? .treasure : (safeKindRoll == 1 ? .rest : .shop)
        var safeRoom = makeRoom(kind: safeKind, index: index, floor: floor, floorIndex: floorIndex, rng: rng, nodeSeed: nodeSeed &+ 11, risk: .safe, side: .left)
        safeRoom.label = "Safe Path"

        let riskyKind: RoomKind = rng.chance(0.4) ? .elite : .combat
        var riskyRoom = makeRoom(kind: riskyKind, index: index, floor: floor, floorIndex: floorIndex, rng: rng, nodeSeed: nodeSeed &+ 23, risk: .risky, side: .right)
        riskyRoom.goldReward += rng.int(12, 28) + floorIndex * 3
        riskyRoom.label = "Perilous Path"

        return LaneNode(id: "n\(index)", index: index, isFork: true, main: safeRoom, left: safeRoom, right: riskyRoom, chosenSide: nil, cleared: false)
    }

    private static func makeRoom(kind: RoomKind, index: Int, floor: FloorDef, floorIndex: Int, rng: SeededRNG, nodeSeed: UInt64, risk: RoomRisk, side: SwipeDirection?) -> RoomInstance {
        var room = RoomInstance(id: "r\(index)\(side?.rawValue ?? "m")", kind: kind, rewardSeed: nodeSeed, risk: risk, label: kind.title)
        switch kind {
        case .combat:
            room.enemyId = rng.pick(floor.normalEnemyIds) ?? floor.normalEnemyIds.first
            room.goldReward = rng.int(5, 14) + floorIndex * 2
        case .elite:
            room.enemyId = rng.pick(floor.eliteEnemyIds) ?? floor.eliteEnemyIds.first
            room.goldReward = rng.int(16, 30) + floorIndex * 4
        case .treasure:
            room.goldReward = rng.int(10, 22) + floorIndex * 3
        case .shop:
            room.goldReward = 0
        case .shrine:
            room.goldReward = 0
            room.shrineTitle = shrineTitle(rng: rng)
            room.shrineOptionLabels = ["Accept the offering", "Refuse and pass"]
        case .rest:
            room.goldReward = 0
        case .trap:
            room.trapDamage = rng.int(6, 12) + floorIndex * 2
            room.goldReward = rng.int(0, 6)
        case .fork, .boss:
            break
        }
        return room
    }

    private static func shrineTitle(rng: SeededRNG) -> String {
        let titles = [
            "A blood altar thrums with power.",
            "An ancient idol regards you coldly.",
            "A forgotten shrine offers a bargain.",
            "A rune circle glows with promise.",
            "A whispering well demands a price."
        ]
        return rng.pick(titles) ?? titles[0]
    }
}
