import LumiUI
import SwiftUI

/// 练习界面：目标文本 + 实时指标 + 屏幕键盘。
struct TypingPracticeView: View {
    @ObservedObject var viewModel: TypingViewModel
    @State private var now = Date()
    @State private var showsFingers = true
    @State private var monitor: Any?

    var body: some View {
        if let session = viewModel.session, let layout = viewModel.layout {
            content(session: session, layout: layout)
                .onAppear { installMonitor() }
                .onDisappear { removeMonitor() }
                .task {
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .milliseconds(500))
                        now = Date()
                    }
                }
        }
    }

    private func content(session: TypingViewModel.Session, layout: KeyboardLayout) -> some View {
        VStack(spacing: 14) {
            header(session: session)

            if let metrics = viewModel.metrics(now: now) {
                metricsRow(session: session, metrics: metrics)
            }

            AppCard(cornerRadius: 14, padding: EdgeInsets(top: 18, leading: 18, bottom: 18, trailing: 18)) {
                Text(targetText(session: session, layout: layout))
                    .font(.system(size: 22, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.disabled)
            }

            if session.engine.isFinished {
                resultCard(session: session)
            } else {
                KeyboardView(
                    layout: layout,
                    nextStroke: session.engine.nextStroke,
                    missedStroke: session.missedStroke,
                    showsFingers: showsFingers
                )

                HStack {
                    Toggle(pluginLocalization.string("Show finger zones"), isOn: $showsFingers)
                        .toggleStyle(.switch)
                        .controlSize(.small)
                    Spacer()
                    Text(pluginLocalization.string("Wrong keys do not move forward. Press the highlighted key."))
                        .font(.caption)
                        .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))
                }
            }
        }
    }

    // MARK: - 头部

    private func header(session: TypingViewModel.Session) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(pluginLocalization.string(session.lesson.titleKey))
                    .font(.system(size: 16, weight: .semibold))
                Text(verbatim: "\(session.engine.position) / \(session.strokes.count)")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))
            }

            Spacer()

            AppButton(pluginLocalization.string("Restart"), systemImage: "arrow.counterclockwise", style: .secondary, size: .small) {
                viewModel.restart()
            }

            AppButton(pluginLocalization.string("Back to Courses"), systemImage: "chevron.left", style: .ghost, size: .small) {
                viewModel.quit()
            }
        }
    }

    // MARK: - 指标

    private func metricsRow(session: TypingViewModel.Session, metrics: TypingMetrics) -> some View {
        HStack(spacing: 10) {
            metricTile(value: String(format: "%.0f", metrics.wordsPerMinute), label: pluginLocalization.string("WPM"))
            metricTile(value: String(format: "%.1f%%", metrics.accuracy * 100), label: pluginLocalization.string("Accuracy"))
            metricTile(value: clockText(metrics.elapsed), label: pluginLocalization.string("Time"))
            metricTile(value: String(format: "%d", metrics.errors), label: pluginLocalization.string("Errors"))
        }
    }

    private func metricTile(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(verbatim: value)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .monospacedDigit()
            Text(label)
                .font(.caption2)
                .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.adaptive(light: "F2F2F7", dark: "2C2C2E").opacity(0.6))
        .cornerRadius(10)
    }

    // MARK: - 目标文本

    private func targetText(session: TypingViewModel.Session, layout: KeyboardLayout) -> AttributedString {
        var result = AttributedString()
        for (index, stroke) in session.strokes.enumerated() {
            var piece = AttributedString(layout.character(for: stroke))
            if index < session.engine.position {
                piece.foregroundColor = .secondary
            } else if index == session.engine.position {
                piece.foregroundColor = .accentColor
                piece.underlineStyle = .single
            }
            result += piece
        }
        return result
    }

    // MARK: - 结果

    private func resultCard(session: TypingViewModel.Session) -> some View {
        let metrics = session.engine.metrics(now: now)
        return AppCard(cornerRadius: 14, padding: EdgeInsets(top: 18, leading: 18, bottom: 18, trailing: 18)) {
            VStack(spacing: 14) {
                Text(pluginLocalization.string("Lesson Complete"))
                    .font(.system(size: 18, weight: .semibold))

                Text(pluginLocalization.string("Speed comes from accuracy. Keep the rhythm steady."))
                    .font(.callout)
                    .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))

                HStack(spacing: 10) {
                    AppButton(pluginLocalization.string("Practice Again"), systemImage: "arrow.counterclockwise", style: .secondary, size: .medium) {
                        viewModel.restart()
                    }

                    if let next = viewModel.nextLesson {
                        AppButton(pluginLocalization.string("Next Lesson"), systemImage: "arrow.right", style: .primary, size: .medium) {
                            viewModel.start(next)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .overlay(alignment: .topTrailing) {
            Text(verbatim: String(format: "%.0f WPM · %.1f%%", metrics.wordsPerMinute, metrics.accuracy * 100))
                .font(.caption)
                .monospacedDigit()
                .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))
                .padding(12)
        }
    }

    // MARK: - 按键监听

    /// 本地监听不需要辅助功能授权；练习期间吞掉普通按键，避免触发宿主快捷键。
    private func installMonitor() {
        removeMonitor()
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.modifierFlags.contains(.command) { return event }
            if event.keyCode == 53 { return event }
            viewModel.input(
                keyCode: event.keyCode,
                shift: event.modifierFlags.contains(.shift),
                capsLock: event.modifierFlags.contains(.capsLock)
            )
            return nil
        }
    }

    private func removeMonitor() {
        guard let monitor else { return }
        NSEvent.removeMonitor(monitor)
        self.monitor = nil
    }

    // MARK: - 工具

    private func clockText(_ seconds: TimeInterval) -> String {
        let total = Int(seconds)
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
