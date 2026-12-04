import AppKit
import Foundation

/// 打字练习的全部状态：课程进度、当前布局、进行中的练习。
@MainActor
final class TypingViewModel: ObservableObject {
    /// 进行中的一节课。
    struct Session: Equatable {
        let lesson: TypingLesson
        let strokes: [KeyStroke]
        var engine: TypingEngine
        /// 最近一次敲错时「本该按的键」，用于提示。
        var missedStroke: KeyStroke?
    }

    /// 薄弱键位：累计出错最多的键。
    struct WeakKey: Identifiable, Equatable {
        let keyCode: UInt16
        let label: String
        let errors: Int

        var id: UInt16 { keyCode }
    }

    @Published private(set) var records: [String: LessonRecord] = [:]
    @Published private(set) var weakKeyCodes: [String: Int] = [:]
    @Published private(set) var totalPracticeSeconds: Double = 0
    @Published private(set) var layout: KeyboardLayout?
    @Published private(set) var session: Session?
    @Published var errorMessage: String?

    let courses: [TypingCourse] = Curriculum.courses

    private let store: any TypingStoring
    private lazy var orderedLessons: [TypingLesson] = courses.flatMap(\.lessons)

    init(store: any TypingStoring, layout: KeyboardLayout? = KeyboardLayoutService.current()) {
        self.store = store
        self.layout = layout
    }

    // MARK: - 进度

    func load() {
        do {
            guard let snapshot = try store.load() else { return }
            records = snapshot.records
            weakKeyCodes = snapshot.weakKeyCodes
            totalPracticeSeconds = snapshot.totalPracticeSeconds
        } catch {
            errorMessage = pluginLocalization.string("Could not read your progress.")
        }
    }

    func record(for lesson: TypingLesson) -> LessonRecord? {
        records[lesson.id]
    }

    func isCompleted(_ lesson: TypingLesson) -> Bool {
        records[lesson.id]?.isCompleted ?? false
    }

    /// 课程线性解锁：第一课永远可练，之后每节都要先完成上一节。
    func isUnlocked(_ lesson: TypingLesson) -> Bool {
        guard let index = orderedLessons.firstIndex(where: { $0.id == lesson.id }) else { return false }
        guard index > 0 else { return true }
        return isCompleted(orderedLessons[index - 1])
    }

    /// 下一节该练的课：第一节未完成的课。
    var nextLesson: TypingLesson? {
        orderedLessons.first { !isCompleted($0) }
    }

    var completedLessonCount: Int {
        orderedLessons.filter { isCompleted($0) }.count
    }

    var totalLessonCount: Int {
        orderedLessons.count
    }

    func weakKeys(limit: Int = 8) -> [WeakKey] {
        weakKeyCodes
            .compactMap { key, errors -> WeakKey? in
                guard let keyCode = UInt16(key), let label = layout?.character(for: KeyStroke(keyCode: keyCode)),
                      !label.isEmpty else { return nil }
                return WeakKey(keyCode: keyCode, label: label, errors: errors)
            }
            .sorted { $0.errors > $1.errors }
            .prefix(limit)
            .map { $0 }
    }

    func dismissError() {
        errorMessage = nil
    }

    // MARK: - 练习

    func start(_ lesson: TypingLesson) {
        guard let layout else {
            errorMessage = pluginLocalization.string("No keyboard layout is available.")
            return
        }
        let strokes = Curriculum.strokes(for: lesson, layout: layout)
        session = Session(
            lesson: lesson,
            strokes: strokes,
            engine: TypingEngine(strokes: strokes),
            missedStroke: nil
        )
    }

    func restart() {
        guard let lesson = session?.lesson else { return }
        start(lesson)
    }

    func quit() {
        session = nil
    }

    /// 记录一次物理按键，返回是否敲对。
    @discardableResult
    func input(keyCode: UInt16, shift: Bool, capsLock: Bool, now: Date = Date()) -> Bool {
        guard var session, let layout else { return false }
        let stroke = KeyStroke(
            keyCode: keyCode,
            requiresShift: layout.effectiveShift(for: keyCode, shift: shift, capsLock: capsLock)
        )
        let isCorrect = session.engine.input(stroke, now: now)
        session.missedStroke = isCorrect ? nil : session.engine.nextStroke
        let finished = session.engine.isFinished
        self.session = session
        if finished { complete(session) }
        return isCorrect
    }

    /// 当前练习的实时指标；没有进行中的练习时为 nil。
    func metrics(now: Date) -> TypingMetrics? {
        session?.engine.metrics(now: now)
    }

    private func complete(_ session: Session) {
        let metrics = session.engine.metrics(now: session.engine.finishedAt ?? Date())
        var record = records[session.lesson.id] ?? LessonRecord()
        record.attempts += 1
        record.bestWordsPerMinute = max(record.bestWordsPerMinute, metrics.wordsPerMinute)
        record.bestAccuracy = max(record.bestAccuracy, metrics.accuracy)
        record.lastCompletedAt = session.engine.finishedAt
        records[session.lesson.id] = record

        for (keyCode, count) in session.engine.weakKeyCodes {
            weakKeyCodes[String(keyCode), default: 0] += count
        }
        totalPracticeSeconds += metrics.elapsed
        save()
    }

    private func save() {
        do {
            try store.save(TypingSnapshot(
                records: records,
                weakKeyCodes: weakKeyCodes,
                totalPracticeSeconds: totalPracticeSeconds
            ))
        } catch {
            errorMessage = pluginLocalization.string("Could not save your progress.")
        }
    }
}
