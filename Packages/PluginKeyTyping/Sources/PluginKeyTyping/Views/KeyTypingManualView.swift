import LumiUI
import SwiftUI

/// 打字练习说明书。
struct KeyTypingManualView: View {
    @LumiTheme private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            LandingSection(title: L("Getting Started"), icon: "figure.walk") {
                LandingStepFlow(steps: [
                    .init(title: L("Sit and place your hands"), description: L("Rest your index fingers on the keys with the small bumps and keep your wrists relaxed."), icon: "hand.raised"),
                    .init(title: L("Type the highlighted key"), description: L("The on-screen keyboard shows the next key and the finger that should press it."), icon: "keyboard"),
                    .init(title: L("Finish the lesson"), description: L("A lesson ends when the whole text is typed. Your best score is saved automatically."), icon: "checkmark.seal")
                ])
            }

            LandingSection(title: L("Good to Know"), icon: "lightbulb") {
                LandingFeatureGrid(items: [
                    .init(icon: "xmark.circle", tint: theme.primary,
                          title: L("Mistakes stop you"),
                          description: L("A wrong key does not move forward, so the highlight always points at the right key.")),
                    .init(icon: "globe", tint: theme.info,
                          title: L("Any layout, any input method"),
                          description: L("Scoring uses physical key positions, so input methods and layouts never change the result.")),
                    .init(icon: "capslock", tint: theme.success,
                          title: L("Caps Lock is handled"),
                          description: L("Turn Caps Lock on or off and lessons with capitals still judge correctly.")),
                    .init(icon: "internaldrive", tint: theme.warning,
                          title: L("Stored on this Mac"),
                          description: L("Progress lives in a local file and never leaves your Mac."))
                ])
            }
        }
    }

    private func L(_ key: String) -> String {
        pluginLocalization.string(key)
    }
}

#Preview {
    ScrollView {
        KeyTypingManualView()
            .padding(22)
    }
    .frame(width: 560, height: 900)
}
