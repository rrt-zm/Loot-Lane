import Foundation
import SwiftData

@Model
final class GameSaveRecord {
    var slot: Int
    var schemaVersion: Int
    var profileData: Data
    var runStateData: Data?
    var historyData: Data
    var updatedAt: Date

    init(slot: Int, schemaVersion: Int, profileData: Data, runStateData: Data?, historyData: Data, updatedAt: Date) {
        self.slot = slot
        self.schemaVersion = schemaVersion
        self.profileData = profileData
        self.runStateData = runStateData
        self.historyData = historyData
        self.updatedAt = updatedAt
    }
}

struct LoadedSave {
    var profile: ProfileState
    var run: RunState?
    var history: [RunRecord]
}

@MainActor
final class SaveService {
    private let context: ModelContext
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(context: ModelContext) {
        self.context = context
    }

    private func fetchRecord() -> GameSaveRecord? {
        let descriptor = FetchDescriptor<GameSaveRecord>(predicate: #Predicate { $0.slot == 0 })
        return try? context.fetch(descriptor).first
    }

    func load() -> LoadedSave {
        guard let record = fetchRecord() else {
            return LoadedSave(profile: .initial, run: nil, history: [])
        }
        let profile = (try? decoder.decode(ProfileState.self, from: record.profileData)) ?? .initial
        var run: RunState? = nil
        if let runData = record.runStateData {
            run = try? decoder.decode(RunState.self, from: runData)
        }
        let history = (try? decoder.decode([RunRecord].self, from: record.historyData)) ?? []
        return LoadedSave(profile: profile, run: run, history: history)
    }

    func save(profile: ProfileState, run: RunState?, history: [RunRecord]) {
        let profileData = (try? encoder.encode(profile)) ?? Data()
        let runData: Data? = run.flatMap { try? encoder.encode($0) }
        let historyData = (try? encoder.encode(history)) ?? Data()
        if let record = fetchRecord() {
            record.profileData = profileData
            record.runStateData = runData
            record.historyData = historyData
            record.schemaVersion = profile.schemaVersion
            record.updatedAt = Date()
        } else {
            let record = GameSaveRecord(slot: 0, schemaVersion: profile.schemaVersion, profileData: profileData,
                                        runStateData: runData, historyData: historyData, updatedAt: Date())
            context.insert(record)
        }
        try? context.save()
    }

    func wipe() {
        if let record = fetchRecord() {
            context.delete(record)
            try? context.save()
        }
    }
}
