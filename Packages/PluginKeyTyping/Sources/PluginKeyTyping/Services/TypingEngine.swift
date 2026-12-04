import Foundation

/// 一次练习的实时指标。
struct TypingMetrics: Equatable, Sendable {
    let wordsPerMinute: Double
    let charactersPerMinute: Double
    let accuracy: Double
    let elapsed: TimeInterval
    let correctStrokes: Int
    let errors: Int
}

/// 严格模式的打字判定引擎。
///
/// 敲错不前进，必须敲对当前键才能继续：这样屏幕高亮永远指向下一个要按的键，
/// 统计也不会被反复退格污染。判定只看物理键码 + Shift，与输入法无关。
struct TypingEngine: Sendable, Equatable {
    let strokes: [KeyStroke]

    private(set) var position = 0
    private(set) var totalInputs = 0
    private(set) var errors = 0
    /// 敲错时「本该按的键」，用于薄弱键统计。
    private(set) var weakKeyCodes: [UInt16: Int] = [:]
    private(set) var startedAt: Date?
    private(set) var finishedAt: Date?

    init(strokes: [KeyStroke]) {
        self.strokes = strokes
    }

    var isFinished: Bool { position >= strokes.count }

    var nextStroke: KeyStroke? { isFinished ? nil : strokes[position] }

    /// 记录一次按键，返回是否敲对。
    @discardableResult
    mutating func input(_ stroke: KeyStroke, now: Date) -> Bool {
        guard !isFinished else { return false }
        if startedAt == nil { startedAt = now }
        totalInputs += 1

        guard stroke == strokes[position] else {
            errors += 1
            weakKeyCodes[strokes[position].keyCode, default: 0] += 1
            return false
        }

        position += 1
        if isFinished { finishedAt = now }
        return true
    }

    func metrics(now: Date) -> TypingMetrics {
        let elapsed = max((finishedAt ?? now).timeIntervalSince(startedAt ?? now), 0)
        let minutes = elapsed / 60
        let correct = position
        let accuracy = totalInputs > 0 ? Double(totalInputs - errors) / Double(totalInputs) : 1
        return TypingMetrics(
            wordsPerMinute: minutes > 0 ? Double(correct) / 5 / minutes : 0,
            charactersPerMinute: minutes > 0 ? Double(correct) / minutes : 0,
            accuracy: accuracy,
            elapsed: elapsed,
            correctStrokes: correct,
            errors: errors
        )
    }
}
