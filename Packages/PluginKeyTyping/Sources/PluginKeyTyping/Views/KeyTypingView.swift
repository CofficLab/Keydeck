import LumiUI
import SwiftUI

/// 主视图：课程列表 + 进度概览；开始练习后切换到练习界面。
struct KeyTypingView: View {
    @ObservedObject var viewModel: TypingViewModel

    var body: some View {
        VStack(spacing: 12) {
            if let error = viewModel.errorMessage {
                ErrorBanner(message: error) { viewModel.dismissError() }
            }

            if viewModel.session == nil {
                overview
            } else {
                TypingPracticeView(viewModel: viewModel)
            }
        }
        .padding(16)
        .frame(maxWidth: 900)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    // MARK: - 概览

    private var overview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                summary

                ForEach(viewModel.courses) { course in
                    courseSection(course)
                }

                weakKeysSection
            }
            .padding(.bottom, 8)
        }
    }

    private var summary: some View {
        AppCard(cornerRadius: 14, padding: EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)) {
            HStack(spacing: 18) {
                stat(value: "\(viewModel.completedLessonCount) / \(viewModel.totalLessonCount)", label: pluginLocalization.string("Lessons done"))
                stat(value: practiceTimeText, label: pluginLocalization.string("Practice time"))
                stat(value: viewModel.layout?.localizedName ?? "—", label: pluginLocalization.string("Keyboard layout"))

                Spacer()

                if let next = viewModel.nextLesson {
                    AppButton(pluginLocalization.string("Continue"), systemImage: "play.fill", style: .primary, size: .medium) {
                        viewModel.start(next)
                    }
                }
            }
        }
    }

    private func stat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: value)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .lineLimit(1)
            Text(label)
                .font(.caption2)
                .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))
        }
    }

    // MARK: - 课程

    private func courseSection(_ course: TypingCourse) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(pluginLocalization.string(course.titleKey))
                .font(.system(size: 14, weight: .semibold))

            AppCard(cornerRadius: 14, padding: EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)) {
                VStack(spacing: 0) {
                    ForEach(Array(course.lessons.enumerated()), id: \.element.id) { index, lesson in
                        if index > 0 { Divider() }
                        lessonRow(lesson)
                    }
                }
            }
        }
    }

    private func lessonRow(_ lesson: TypingLesson) -> some View {
        let unlocked = viewModel.isUnlocked(lesson)
        let record = viewModel.record(for: lesson)

        return HStack(spacing: 12) {
            Image(systemName: record?.isCompleted == true ? "checkmark.circle.fill" : (unlocked ? "circle" : "lock.fill"))
                .font(.system(size: 15))
                .foregroundStyle(record?.isCompleted == true ? Color(hex: "34C759") : .secondary)

            VStack(alignment: .leading, spacing: 2) {
                Text(pluginLocalization.string(lesson.titleKey))
                    .font(.system(size: 14, weight: .medium))
                Text(lessonSubtitle(lesson, record: record))
                    .font(.caption)
                    .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))
            }

            Spacer()

            AppButton(pluginLocalization.string("Start"), systemImage: "play.fill", style: .secondary, size: .small) {
                viewModel.start(lesson)
            }
            .disabled(!unlocked)
        }
        .padding(.vertical, 8)
    }

    private func lessonSubtitle(_ lesson: TypingLesson, record: LessonRecord?) -> String {
        let kind: String
        switch lesson.kind {
        case .keys: kind = pluginLocalization.string("Key drill")
        case .words: kind = pluginLocalization.string("Words")
        case .sentences: kind = pluginLocalization.string("Sentences")
        }

        guard let record, record.isCompleted else {
            return unlockedHint(lesson, kind: kind)
        }
        return String(
            format: "%@ · %.0f WPM · %.0f%%",
            kind,
            record.bestWordsPerMinute,
            record.bestAccuracy * 100
        )
    }

    private func unlockedHint(_ lesson: TypingLesson, kind: String) -> String {
        viewModel.isUnlocked(lesson)
            ? kind
            : pluginLocalization.string("Finish the previous lesson first")
    }

    // MARK: - 薄弱键

    private var weakKeysSection: some View {
        let keys = viewModel.weakKeys()
        return VStack(alignment: .leading, spacing: 8) {
            Text(pluginLocalization.string("Keys to Work On"))
                .font(.system(size: 14, weight: .semibold))

            if keys.isEmpty {
                Text(pluginLocalization.string("No mistakes recorded yet."))
                    .font(.callout)
                    .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))
            } else {
                AppCard(cornerRadius: 14, padding: EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12)) {
                    HStack(spacing: 8) {
                        ForEach(keys) { key in
                            VStack(spacing: 2) {
                                Text(verbatim: key.label)
                                    .font(.system(size: 15, weight: .semibold, design: .monospaced))
                                Text(verbatim: "\(key.errors)")
                                    .font(.caption2)
                                    .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))
                            }
                            .frame(width: 40, height: 40)
                            .background(Color(hex: "FF453A").opacity(0.12))
                            .cornerRadius(8)
                        }
                        Spacer()
                    }
                }
            }
        }
    }

    // MARK: - 工具

    private var practiceTimeText: String {
        let total = Int(viewModel.totalPracticeSeconds)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        return hours > 0 ? String(format: "%dh %02dm", hours, minutes) : String(format: "%dm", minutes)
    }
}

/// 临时错误提示条。
private struct ErrorBanner: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(Color(hex: "FF453A"))
            Text(message)
                .font(.caption)
                .foregroundColor(Color.adaptive(light: "6B6B7B", dark: "EBEBF5"))
            Spacer()
            AppIconButton(systemImage: "xmark") { onDismiss() }
        }
        .padding(12)
        .background(Color(hex: "FF453A").opacity(0.08))
        .cornerRadius(10)
    }
}
