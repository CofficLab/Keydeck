import Foundation
import Testing
@testable import PluginKeyTyping

@Suite("TypingViewModel")
@MainActor
struct TypingViewModelTests {
    private let base = Date(timeIntervalSince1970: 1_700_000_000)

    private func makeViewModel(store: MemoryTypingStore = MemoryTypingStore()) -> TypingViewModel {
        TypingViewModel(store: store, layout: TestLayout.qwerty)
    }

    /// 把一节课从头敲到尾。
    private func complete(_ lesson: TypingLesson, in viewModel: TypingViewModel) {
        viewModel.start(lesson)
        guard let strokes = viewModel.session?.strokes else { return }
        var now = base
        for stroke in strokes {
            viewModel.input(keyCode: stroke.keyCode, shift: stroke.requiresShift, capsLock: false, now: now)
            now.addTimeInterval(0.2)
        }
    }

    @Test("只有第一课默认解锁")
    func onlyFirstLessonIsUnlocked() {
        let viewModel = makeViewModel()
        let lessons = viewModel.courses.flatMap(\.lessons)
        #expect(viewModel.isUnlocked(lessons[0]))
        #expect(!viewModel.isUnlocked(lessons[1]))
        #expect(viewModel.nextLesson?.id == lessons[0].id)
        #expect(viewModel.completedLessonCount == 0)
    }

    @Test("完成一节课后解锁下一节并落盘")
    func completingUnlocksNextAndPersists() throws {
        let store = MemoryTypingStore()
        let viewModel = makeViewModel(store: store)
        let lessons = viewModel.courses.flatMap(\.lessons)

        complete(lessons[0], in: viewModel)

        #expect(viewModel.isCompleted(lessons[0]))
        #expect(viewModel.isUnlocked(lessons[1]))
        #expect(viewModel.nextLesson?.id == lessons[1].id)

        let record = try #require(viewModel.record(for: lessons[0]))
        #expect(record.attempts == 1)
        #expect(record.bestWordsPerMinute > 0)
        #expect(record.bestAccuracy == 1)

        let saved = try #require(store.saved)
        #expect(saved.records[lessons[0].id]?.attempts == 1)
        #expect(saved.totalPracticeSeconds > 0)
    }

    @Test("敲错不前进，并记到薄弱键里")
    func wrongKeyIsRecorded() throws {
        let viewModel = makeViewModel()
        let lesson = viewModel.courses[0].lessons[0]
        viewModel.start(lesson)
        let strokes = try #require(viewModel.session?.strokes)
        let expected = strokes[0]

        #expect(!viewModel.input(keyCode: 0, shift: false, capsLock: false, now: base))
        #expect(viewModel.session?.engine.position == 0)
        #expect(viewModel.session?.missedStroke == expected)

        var now = base
        for stroke in strokes {
            viewModel.input(keyCode: stroke.keyCode, shift: stroke.requiresShift, capsLock: false, now: now)
            now.addTimeInterval(0.2)
        }
        #expect(viewModel.weakKeys().contains { $0.keyCode == expected.keyCode })
    }

    @Test("Caps Lock 打开时大写字母依然判定正确")
    func capsLockKeepsCapitalsCorrect() throws {
        let viewModel = makeViewModel()
        let lesson = try #require(viewModel.courses.flatMap(\.lessons).first { $0.kind == .sentences })
        viewModel.start(lesson)
        let strokes = try #require(viewModel.session?.strokes)

        let index = try #require(strokes.firstIndex { $0.requiresShift })
        var now = base
        for stroke in strokes.prefix(index) {
            viewModel.input(keyCode: stroke.keyCode, shift: stroke.requiresShift, capsLock: false, now: now)
            now.addTimeInterval(0.1)
        }

        let target = strokes[index]
        #expect(!viewModel.input(keyCode: target.keyCode, shift: true, capsLock: true, now: now))
        #expect(viewModel.input(keyCode: target.keyCode, shift: false, capsLock: true, now: now))
    }

    @Test("读入已有进度")
    func loadsSavedProgress() throws {
        let lessons = Curriculum.courses.flatMap(\.lessons)
        let store = MemoryTypingStore(initial: TypingSnapshot(
            records: [lessons[0].id: LessonRecord(attempts: 3, bestWordsPerMinute: 28, bestAccuracy: 0.93)],
            weakKeyCodes: ["38": 5, "0": 2],
            totalPracticeSeconds: 180
        ))
        let viewModel = makeViewModel(store: store)
        viewModel.load()

        #expect(viewModel.isCompleted(lessons[0]))
        #expect(viewModel.isUnlocked(lessons[1]))
        #expect(viewModel.nextLesson?.id == lessons[1].id)
        #expect(viewModel.totalPracticeSeconds == 180)

        let weakKeys = viewModel.weakKeys()
        #expect(weakKeys.first?.keyCode == 38)
        #expect(weakKeys.first?.label == "j")
        #expect(weakKeys.count == 2)
    }

    @Test("重新开始会重置进度但保留课程")
    func restartResetsPosition() throws {
        let viewModel = makeViewModel()
        let lesson = viewModel.courses[0].lessons[0]
        viewModel.start(lesson)
        let first = try #require(viewModel.session?.strokes)
        viewModel.input(keyCode: first[0].keyCode, shift: false, capsLock: false, now: base)
        #expect(viewModel.session?.engine.position == 1)

        viewModel.restart()
        #expect(viewModel.session?.engine.position == 0)
        #expect(viewModel.session?.strokes == first)
    }

    @Test("退出练习会清空会话")
    func quitClearsSession() {
        let viewModel = makeViewModel()
        viewModel.start(viewModel.courses[0].lessons[0])
        viewModel.quit()
        #expect(viewModel.session == nil)
    }
}
