import SwiftUI
import UIKit
import AudioToolbox

@MainActor
final class FeedbackManager {
    var hapticsEnabled = true
    var soundEnabled = true

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let notifier = UINotificationFeedbackGenerator()
    private let selection = UISelectionFeedbackGenerator()

    func prepare() {
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
    }

    func tap() {
        guard hapticsEnabled else { return }
        selection.selectionChanged()
    }

    func light() {
        guard hapticsEnabled else { return }
        lightImpact.impactOccurred()
    }

    func medium() {
        guard hapticsEnabled else { return }
        mediumImpact.impactOccurred()
    }

    func heavy() {
        guard hapticsEnabled else { return }
        heavyImpact.impactOccurred()
    }

    func rigid(_ intensity: CGFloat = 1.0) {
        guard hapticsEnabled else { return }
        rigidImpact.impactOccurred(intensity: intensity)
    }

    func success() {
        guard hapticsEnabled else { return }
        notifier.notificationOccurred(.success)
    }

    func warning() {
        guard hapticsEnabled else { return }
        notifier.notificationOccurred(.warning)
    }

    func error() {
        guard hapticsEnabled else { return }
        notifier.notificationOccurred(.error)
    }

    func click() {
        guard soundEnabled else { return }
        AudioServicesPlaySystemSound(1104)
    }

    func chime() {
        guard soundEnabled else { return }
        AudioServicesPlaySystemSound(1057)
    }
}
