import LumiUI
import SwiftUI

/// 打字练习关于视图。
struct KeyTypingAboutView: View {
    @LumiTheme private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            hero
            capabilitiesSection
            howItWorksSection
        }
    }

    // MARK: - Hero

    private var hero: some View {
        LandingHero(
            icon: "keyboard",
            accent: theme.primary,
            tagline: L("Learn touch typing offline, one key at a time."),
            chips: [
                L("Offline"),
                L("Touch typing"),
                L("Finger zones"),
                L("Progress")
            ],
            metrics: [
                .init(value: "\(Curriculum.courses.count)", label: L("courses")),
                .init(value: "\(Curriculum.courses.reduce(0) { $0 + $1.lessons.count })", label: L("lessons")),
                .init(value: "100%", label: L("on device"))
            ]
        )
        .landingAppear()
    }

    // MARK: - 核心能力

    private var capabilitiesSection: some View {
        LandingSection(title: L("Core Capabilities"), icon: "square.grid.2x2") {
            LandingFeatureGrid(items: [
                .init(icon: "hand.raised.fill", tint: theme.primary,
                      title: L("Real touch typing"),
                      description: L("Every key is judged by its physical position, so any keyboard layout works.")),
                .init(icon: "keyboard.fill", tint: theme.info,
                      title: L("On-screen keyboard"),
                      description: L("The next key lights up and each key is tinted with the finger that owns it.")),
                .init(icon: "chart.line.uptrend.xyaxis", tint: theme.success,
                      title: L("Speed and accuracy"),
                      description: L("Each lesson records your best words per minute and accuracy.")),
                .init(icon: "exclamationmark.triangle", tint: theme.warning,
                      title: L("Weak key tracking"),
                      description: L("Mistakes are counted per key so you know which fingers need work."))
            ])
        }
        .landingAppear(delay: 0.05)
    }

    // MARK: - 使用步骤

    private var howItWorksSection: some View {
        LandingSection(title: L("How It Works"), icon: "gearshape.2") {
            LandingStepFlow(steps: [
                .init(title: L("Pick a lesson"), description: L("Start on the home row and unlock the next lesson by finishing the one before."), icon: "list.bullet"),
                .init(title: L("Follow the highlight"), description: L("Press the key shown on the on-screen keyboard and keep your eyes on the text."), icon: "keyboard"),
                .init(title: L("Watch your numbers"), description: L("Speed, accuracy and mistakes update while you type."), icon: "gauge.with.dots.needle.33percent")
            ])
        }
        .landingAppear(delay: 0.1)
    }

    // MARK: - Localization

    private func L(_ key: String) -> String {
        pluginLocalization.string(key)
    }
}

#Preview {
    ScrollView {
        KeyTypingAboutView()
            .padding(22)
    }
    .frame(width: 560, height: 900)
}
