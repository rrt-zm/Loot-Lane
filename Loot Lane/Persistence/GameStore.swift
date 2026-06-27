import SwiftUI
import Observation

enum AppScreen: Equatable {
    case onboarding
    case hub
    case loadout
    case run
    case summary
}

enum RunPhase: Equatable {
    case exploring
    case combat(CombatReport)
    case reward([RewardOption])
    case skillDraft([SkillDef])
    case shop([ShopOffer])
    case shrine(RoomInstance)
    case descend
    case ended
}

struct RunSummary: Equatable {
    var outcome: RunOutcome
    var className: String
    var floorReached: Int
    var depth: Int
    var kills: Int
    var gold: Int
    var soulsEarned: Int
    var causeOfDeath: String
    var buildTag: String
    var difficulty: GameDifficulty
    var questSouls: Int
    var isDaily: Bool
}

struct ToastMessage: Identifiable, Equatable {
    var id: Int
    var text: String
    var glyph: String
    var tone: LogTone
}

struct AchievementPopup: Identifiable, Equatable {
    var id: String
    var name: String
    var detail: String
    var glyph: String
}

@MainActor
@Observable
final class GameStore {
    var profile: ProfileState
    var run: RunState?
    var history: [RunRecord]

    var screen: AppScreen
    var phase: RunPhase = .exploring
    var summary: RunSummary?

    var toasts: [ToastMessage] = []
    var achievementQueue: [AchievementPopup] = []
    var lastSwipe: SwipeDirection?
    var combatPulse: Int = 0

    private var toastCounter = 0
    private var pendingRewards: [RewardOption]? = nil
    private var pendingSkills: [SkillDef]? = nil
    private var pendingDescend = false
    private var activeCombatRoom: RoomInstance?
    private var activeEnemy: EnemyDef?
    private var levelBeforeCombat = 1

    private let saveService: SaveService
    let feedback = FeedbackManager()

    init(saveService: SaveService) {
        self.saveService = saveService
        let loaded = saveService.load()
        self.profile = loaded.profile
        self.run = loaded.run
        self.history = loaded.history
        self.screen = loaded.profile.tutorialSeen ? .hub : .onboarding
        if loaded.run != nil { self.screen = .run }
        applySettings()
    }

    func applySettings() {
        Theme.palette = profile.settings.lighterTheme ? .lighter : .standard
        feedback.hapticsEnabled = profile.settings.hapticsEnabled
        feedback.soundEnabled = profile.settings.soundEnabled
        feedback.prepare()
    }

    func persist() {
        saveService.save(profile: profile, run: run, history: history)
    }

    var animationsEnabled: Bool { !profile.settings.reducedMotion }

    func toast(_ text: String, glyph: String, tone: LogTone) {
        toastCounter += 1
        let message = ToastMessage(id: toastCounter, text: text, glyph: glyph, tone: tone)
        toasts.append(message)
        let id = message.id
        Task {
            try? await Task.sleep(nanoseconds: 1_900_000_000)
            self.toasts.removeAll { $0.id == id }
        }
    }

    func toast(_ feedbackItem: EngineFeedback) {
        toast(feedbackItem.text, glyph: feedbackItem.glyph, tone: feedbackItem.tone)
    }

    private func enqueueAchievements(_ defs: [AchievementDef]) {
        for def in defs {
            achievementQueue.append(AchievementPopup(id: def.id, name: def.name, detail: def.detail, glyph: def.glyph))
        }
        if !defs.isEmpty { feedback.success() }
    }

    func dismissAchievement(_ id: String) {
        achievementQueue.removeAll { $0.id == id }
    }

    func loadoutBonuses() -> LoadoutBonuses {
        MetaService.bonuses(from: profile)
    }

    func completeOnboarding() {
        profile.tutorialSeen = true
        screen = .hub
        persist()
    }

    func replayTutorial() {
        screen = .onboarding
    }

    func beginLoadout() {
        screen = .loadout
    }

    func backToHub() {
        screen = .hub
        persist()
    }

    func startRun(classId: String, difficulty: GameDifficulty, isDaily: Bool, challengeIds: [String]) {
        guard let classDef = GameContent.classDef(classId) else { return }
        let seed = isDaily ? MetaService.dailySeed() : SeedFactory.random()
        let bonuses = loadoutBonuses()
        let newRun = RunEngine.makeRun(classDef: classDef, difficulty: difficulty, isDaily: isDaily,
                                       challengeIds: challengeIds, seed: seed, bonuses: bonuses, startDate: Date())
        ProgressService.mergeCodex(&profile, run: newRun)
        run = newRun
        phase = .exploring
        screen = .run
        pendingRewards = nil
        pendingSkills = nil
        pendingDescend = false
        persist()
    }

    func resumeRun() {
        guard run != nil else { return }
        phase = .exploring
        screen = .run
    }

    var currentNode: LaneNode? { run?.currentNode }

    func availableGestures() -> Set<SwipeDirection> {
        guard let run, run.outcome == nil, phase == .exploring else { return [] }
        var set: Set<SwipeDirection> = []
        if let node = run.currentNode {
            if node.isFork && node.chosenSide == nil {
                set.insert(.left)
                set.insert(.right)
            } else {
                set.insert(.up)
            }
        }
        if run.restCharges > 0 { set.insert(.down) }
        return set
    }

    func handleSwipe(_ direction: SwipeDirection) {
        guard var current = run, current.outcome == nil, phase == .exploring else { return }
        guard let node = current.currentNode else { return }
        lastSwipe = direction

        if direction == .down {
            if let fb = RunEngine.retreatHeal(&current) {
                run = current
                feedback.medium()
                toast(fb)
                persist()
            } else {
                feedback.warning()
                toast("No rest charges remain.", glyph: "xmark.circle", tone: .bad)
            }
            return
        }

        if node.isFork && node.chosenSide == nil {
            if direction == .left || direction == .right {
                RunEngine.chooseFork(&current, side: direction)
                run = current
                feedback.medium()
                let room = direction == .left ? (node.left ?? node.main) : (node.right ?? node.main)
                resolveRoom(room)
            } else {
                feedback.warning()
                toast("Swipe left or right to choose a path.", glyph: "arrow.left.arrow.right", tone: .neutral)
            }
            return
        }

        if direction == .up {
            feedback.light()
            resolveRoom(node.activeRoom)
        }
    }

    private func resolveRoom(_ room: RoomInstance) {
        guard var current = run else { return }
        switch room.kind {
        case .combat, .elite, .boss:
            guard let enemyId = room.enemyId, let enemy = GameContent.enemy(enemyId) else {
                advanceAndContinue()
                return
            }
            activeCombatRoom = room
            activeEnemy = enemy
            levelBeforeCombat = current.level
            let seed = RunEngine.combatSeed(for: current, room: room)
            let report = CombatResolver.resolve(run: current, enemy: enemy, seed: seed)
            combatPulse += 1
            phase = .combat(report)
            feedback.heavy()
        case .treasure:
            let seed = RunEngine.combatSeed(for: current, room: room)
            let choices = LootService.rewardChoices(run: current, seed: seed, count: 3, allowSkill: false)
            pendingRewards = choices
            pendingDescend = false
            RunEngine.appendLog(&current, text: "You find a hidden cache.", icon: "shippingbox.fill", tone: .loot)
            run = current
            presentNextOrAdvance()
        case .shop:
            let seed = RunEngine.combatSeed(for: current, room: room)
            let offers = LootService.shopOffers(run: current, seed: seed)
            phase = .shop(offers)
            feedback.tap()
        case .shrine:
            phase = .shrine(room)
            feedback.tap()
        case .rest:
            let fb = RunEngine.restRoom(&current)
            run = current
            feedback.success()
            toast(fb)
            advanceAndContinue()
        case .trap:
            let fb = RunEngine.applyTrap(&current, room: room)
            run = current
            feedback.error()
            toast(fb)
            if current.outcome == .died {
                endRun()
            } else {
                advanceAndContinue()
            }
        case .fork:
            advanceAndContinue()
        }
    }

    func resolveCombatPresentation() {
        guard var current = run, let room = activeCombatRoom, let enemy = activeEnemy,
              case let .combat(report) = phase else { return }

        let combatAchievements = ProgressService.recordCombat(&profile, report: report, enemy: enemy)
        enqueueAchievements(combatAchievements)

        let feedbacks = RunEngine.applyCombatOutcome(&current, room: room, enemy: enemy, report: report)
        run = current
        for fb in feedbacks { toast(fb) }
        enqueueAchievements(ProgressService.recordGold(&profile, currentGold: current.gold))

        if report.heroWon {
            feedback.success()
            let leveled = current.level > levelBeforeCombat
            if leveled {
                let seed = RunEngine.combatSeed(for: current, room: room) ^ 0xABCDEF
                let skills = LootService.skillDraft(run: current, seed: seed, count: 3)
                if !skills.isEmpty { pendingSkills = skills }
            }
            if room.kind == .elite || room.kind == .boss {
                let seed = RunEngine.combatSeed(for: current, room: room) ^ 0x99AA
                let count = room.kind == .boss ? 3 : 3
                pendingRewards = LootService.rewardChoices(run: current, seed: seed, count: count, allowSkill: false)
            }
            pendingDescend = (room.kind == .boss)
            activeCombatRoom = nil
            activeEnemy = nil
            presentNextOrAdvance()
        } else {
            RunEngine.markDeath(&current, cause: "Slain by \(enemy.name) on \(GameContent.floor(current.floorIndex).name).")
            run = current
            feedback.error()
            activeCombatRoom = nil
            activeEnemy = nil
            endRun()
        }
    }

    private func presentNextOrAdvance() {
        if let skills = pendingSkills {
            pendingSkills = nil
            phase = .skillDraft(skills)
            return
        }
        if let rewards = pendingRewards {
            pendingRewards = nil
            phase = .reward(rewards)
            return
        }
        if pendingDescend {
            pendingDescend = false
            advancePastBoss()
            return
        }
        advanceAndContinue()
    }

    func pickReward(_ option: RewardOption) {
        guard var current = run else { return }
        let fb = RunEngine.applyReward(&current, option: option)
        run = current
        feedback.success()
        toast(fb)
        enqueueAchievements(ProgressService.recordGold(&profile, currentGold: current.gold))
        persist()
        presentNextOrAdvance()
    }

    func skipReward() {
        feedback.tap()
        presentNextOrAdvance()
    }

    func pickSkill(_ skill: SkillDef) {
        guard var current = run else { return }
        if !current.skillIds.contains(skill.id) { current.skillIds.append(skill.id) }
        RunEngine.clampHealth(&current)
        run = current
        feedback.success()
        toast("Learned \(skill.name)", glyph: "sparkles", tone: .good)
        persist()
        presentNextOrAdvance()
    }

    func buy(_ offer: ShopOffer) {
        guard var current = run else { return }
        if RunEngine.buyOffer(&current, offer: offer) {
            run = current
            feedback.success()
            toast("Purchased \(offer.title)", glyph: "cart.fill", tone: .loot)
            persist()
            if case var .shop(offers) = phase {
                offers.removeAll { $0.id == offer.id }
                phase = .shop(offers)
            }
        } else {
            feedback.warning()
            toast("Not enough gold.", glyph: "dollarsign.circle", tone: .bad)
        }
    }

    func leaveShop() {
        feedback.tap()
        advanceAndContinue()
    }

    func resolveShrine(accept: Bool) {
        guard var current = run, case let .shrine(room) = phase else { return }
        let seed = RunEngine.combatSeed(for: current, room: room) ^ 0x5151
        let fb = RunEngine.applyShrine(&current, accept: accept, seed: seed)
        RunEngine.appendLog(&current, text: fb.text, icon: room.shrineOptionLabels.isEmpty ? "flame.circle.fill" : "flame.circle.fill", tone: fb.tone)
        run = current
        feedback.medium()
        toast(fb)
        enqueueAchievements(ProgressService.recordGold(&profile, currentGold: current.gold))
        persist()
        if current.currentHealth <= 0 {
            RunEngine.markDeath(&current, cause: "Consumed by a shrine's bargain.")
            run = current
            endRun()
        } else {
            advanceAndContinue()
        }
    }

    func usePotion(at index: Int) {
        guard var current = run, phase == .exploring else { return }
        if let fb = RunEngine.usePotion(&current, at: index) {
            run = current
            feedback.medium()
            toast(fb)
            persist()
        }
    }

    func dropRelic(at index: Int) {
        guard var current = run else { return }
        if RunEngine.dropRelic(&current, at: index) {
            run = current
            feedback.tap()
            persist()
        }
    }

    private func advanceAndContinue() {
        guard var current = run else { return }
        RunEngine.advance(&current)
        run = current
        phase = .exploring
        enqueueAchievements(ProgressService.recordFloor(&profile, floor: current.maxFloorReached))
        persist()
    }

    private func advancePastBoss() {
        guard var current = run else { return }
        RunEngine.advance(&current)
        run = current
        enqueueAchievements(ProgressService.recordFloor(&profile, floor: current.floorIndex))
        descendOrVictory()
    }

    private func descendOrVictory() {
        guard var current = run else { return }
        let finished = RunEngine.descend(&current)
        run = current
        if finished {
            feedback.success()
            endRun()
        } else {
            phase = .exploring
            feedback.heavy()
            toast("Descending to \(GameContent.floor(current.floorIndex).name)", glyph: "arrow.down.circle.fill", tone: .neutral)
            persist()
        }
    }

    func abandonRun() {
        guard var current = run else { return }
        current.outcome = .abandoned
        current.causeOfDeath = "You abandoned the descent."
        run = current
        endRun()
    }

    private func endRun() {
        guard var current = run else { return }
        if current.outcome == nil { current.outcome = .died }
        let buildTag = HeroBuilder.profile(for: current).primaryTag
        let souls = MetaService.soulsEarned(for: current, profile: profile)
        profile.souls += souls
        let delta = ProgressService.finishRun(&profile, run: current, soulsEarned: souls, buildTag: buildTag)
        enqueueAchievements(delta.unlockedAchievements)

        if current.isDaily, current.outcome != .abandoned {
            profile.dailyCompletedKey = MetaService.todayKey()
        }

        let record = RunRecord(
            id: "run-\(history.count)-\(Int(current.startedAt.timeIntervalSince1970))",
            date: current.startedAt,
            classId: current.classId,
            className: current.heroName,
            floorReached: current.maxFloorReached,
            depth: current.depth,
            kills: current.kills,
            gold: current.gold,
            soulsEarned: souls,
            outcome: current.outcome ?? .died,
            causeOfDeath: current.causeOfDeath,
            buildTag: buildTag,
            difficulty: current.difficulty,
            isDaily: current.isDaily
        )
        history.insert(record, at: 0)
        if history.count > 50 { history = Array(history.prefix(50)) }

        summary = RunSummary(
            outcome: current.outcome ?? .died,
            className: current.heroName,
            floorReached: current.maxFloorReached,
            depth: current.depth,
            kills: current.kills,
            gold: current.gold,
            soulsEarned: souls,
            causeOfDeath: current.causeOfDeath,
            buildTag: buildTag,
            difficulty: current.difficulty,
            questSouls: delta.soulsFromQuests,
            isDaily: current.isDaily
        )

        run = nil
        phase = .ended
        screen = .summary
        persist()
    }

    func finishSummary() {
        summary = nil
        screen = .hub
        persist()
    }

    func purchaseUpgrade(_ id: String) {
        if MetaService.purchase(&profile, upgradeId: id) {
            feedback.success()
            persist()
        } else {
            feedback.warning()
        }
    }

    func updateSettings(_ mutate: (inout GameSettings) -> Void) {
        mutate(&profile.settings)
        applySettings()
        persist()
    }

    func resetProgress() {
        profile = .initial
        run = nil
        history = []
        summary = nil
        screen = .onboarding
        applySettings()
        saveService.wipe()
        persist()
    }

    var dailyAvailable: Bool {
        profile.dailyCompletedKey != MetaService.todayKey()
    }

    func claimableUnlockedClasses() -> [ClassDef] {
        GameContent.classes.filter { profile.isClassUnlocked($0.id) }
    }
}
