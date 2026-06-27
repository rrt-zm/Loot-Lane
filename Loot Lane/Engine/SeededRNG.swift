import Foundation

final class SeededRNG {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 0x123456789ABCDEF : seed
    }

    func nextRaw() -> UInt64 {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    func double01() -> Double {
        Double(nextRaw() >> 11) / Double(1 << 53)
    }

    func double(_ lower: Double, _ upper: Double) -> Double {
        guard upper > lower else { return lower }
        return lower + double01() * (upper - lower)
    }

    func int(_ lower: Int, _ upper: Int) -> Int {
        guard upper > lower else { return lower }
        let span = UInt64(upper - lower + 1)
        return lower + Int(nextRaw() % span)
    }

    func chance(_ probability: Double) -> Bool {
        double01() < probability
    }

    func pick<T>(_ array: [T]) -> T? {
        guard !array.isEmpty else { return nil }
        return array[int(0, array.count - 1)]
    }

    func shuffled<T>(_ array: [T]) -> [T] {
        var result = array
        guard result.count > 1 else { return result }
        for i in stride(from: result.count - 1, to: 0, by: -1) {
            let j = int(0, i)
            result.swapAt(i, j)
        }
        return result
    }

    func weightedPick<T>(_ items: [T], weight: (T) -> Int) -> T? {
        let weights = items.map { max(0, weight($0)) }
        let total = weights.reduce(0, +)
        guard total > 0 else { return items.first }
        var roll = int(1, total)
        for (index, w) in weights.enumerated() {
            roll -= w
            if roll <= 0 { return items[index] }
        }
        return items.last
    }

    func subSeed(_ salt: UInt64) -> UInt64 {
        let mixed = (state ^ salt) &* 0x9E3779B97F4A7C15
        return mixed ^ (mixed >> 29)
    }
}

enum SeedFactory {
    static func dailySeed(for dateKey: String) -> UInt64 {
        var hash: UInt64 = 1469598103934665603
        for byte in dateKey.utf8 {
            hash = (hash ^ UInt64(byte)) &* 1099511628211
        }
        return hash
    }

    static func random() -> UInt64 {
        UInt64.random(in: 1...UInt64.max)
    }

    static func dateKey(from date: Date) -> String {
        let calendar = Calendar(identifier: .gregorian)
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 2000
        let month = components.month ?? 1
        let day = components.day ?? 1
        return String(format: "%04d-%02d-%02d", year, month, day)
    }
}
