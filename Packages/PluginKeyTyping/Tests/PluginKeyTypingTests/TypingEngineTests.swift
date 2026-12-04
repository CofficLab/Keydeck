import Foundation
import Testing
@testable import PluginKeyTyping

@Suite("TypingEngine")
struct TypingEngineTests {
    private let start = Date(timeIntervalSince1970: 1_700_000_000)

    private func engine(_ strokes: [KeyStroke]) -> TypingEngine {
        TypingEngine(strokes: strokes)
    }

    @Test("按对才前进，按错原地不动")
    func strictAdvance() {
        var subject = engine([KeyStroke(keyCode: 3), KeyStroke(keyCode: 38)])

        let first = subject.input(KeyStroke(keyCode: 3), now: start)
        #expect(first)
        #expect(subject.position == 1)

        let wrong = subject.input(KeyStroke(keyCode: 0), now: start)
        #expect(!wrong)
        #expect(subject.position == 1)
        #expect(subject.errors == 1)
        #expect(subject.weakKeyCodes[38] == 1)
        #expect(subject.nextStroke == KeyStroke(keyCode: 38))
    }

    @Test("敲错不计入进度")
    func metricsCountOnlyCorrectStrokes() {
        var subject = engine([KeyStroke(keyCode: 3), KeyStroke(keyCode: 38), KeyStroke(keyCode: 2)])
        subject.input(KeyStroke(keyCode: 3), now: start)
        subject.input(KeyStroke(keyCode: 0), now: start)
        subject.input(KeyStroke(keyCode: 38), now: start.addingTimeInterval(30))
        subject.input(KeyStroke(keyCode: 2), now: start.addingTimeInterval(60))

        #expect(subject.isFinished)
        let metrics = subject.metrics(now: start.addingTimeInterval(60))
        #expect(metrics.correctStrokes == 3)
        #expect(metrics.errors == 1)
        #expect(metrics.elapsed == 60)
        #expect(metrics.accuracy == 0.75)
        #expect(metrics.wordsPerMinute == 0.6)
    }

    @Test("Shift 也是判定的一部分")
    func shiftIsPartOfTheStroke() {
        var subject = engine([KeyStroke(keyCode: 0, requiresShift: true)])

        let withoutShift = subject.input(KeyStroke(keyCode: 0), now: start)
        #expect(!withoutShift)
        #expect(subject.position == 0)

        let withShift = subject.input(KeyStroke(keyCode: 0, requiresShift: true), now: start)
        #expect(withShift)
        #expect(subject.isFinished)
    }

    @Test("开始之前没有耗时")
    func idleMetrics() {
        let subject = engine([KeyStroke(keyCode: 3)])
        let metrics = subject.metrics(now: start)
        #expect(metrics.elapsed == 0)
        #expect(metrics.wordsPerMinute == 0)
        #expect(metrics.accuracy == 1)
    }

    @Test("敲完之后不再接受输入")
    func finishedIgnoresInput() {
        var subject = engine([KeyStroke(keyCode: 3)])
        subject.input(KeyStroke(keyCode: 3), now: start)

        let afterFinish = subject.input(KeyStroke(keyCode: 3), now: start)
        #expect(!afterFinish)
        #expect(subject.totalInputs == 1)
    }
}
