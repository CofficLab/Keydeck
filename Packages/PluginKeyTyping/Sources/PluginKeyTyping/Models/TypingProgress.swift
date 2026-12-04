import Foundation

/// 单节课的最好成绩。
struct LessonRecord: Codable, Equatable, Sendable {
    var attempts: Int
    var bestWordsPerMinute: Double
    var bestAccuracy: Double
    var lastCompletedAt: Date?

    init(
        attempts: Int = 0,
        bestWordsPerMinute: Double = 0,
        bestAccuracy: Double = 0,
        lastCompletedAt: Date? = nil
    ) {
        self.attempts = attempts
        self.bestWordsPerMinute = bestWordsPerMinute
        self.bestAccuracy = bestAccuracy
        self.lastCompletedAt = lastCompletedAt
    }

    var isCompleted: Bool { attempts > 0 }
}

/// 落盘的完整状态：各课成绩 + 薄弱键位统计 + 累计练习时长。
struct TypingSnapshot: Codable, Equatable, Sendable {
    static let currentSchemaVersion = 1

    var schemaVersion: Int
    /// key 为课程 id。
    var records: [String: LessonRecord]
    /// key 为键码字符串，value 为累计错误次数。
    var weakKeyCodes: [String: Int]
    var totalPracticeSeconds: Double

    init(
        schemaVersion: Int = TypingSnapshot.currentSchemaVersion,
        records: [String: LessonRecord] = [:],
        weakKeyCodes: [String: Int] = [:],
        totalPracticeSeconds: Double = 0
    ) {
        self.schemaVersion = schemaVersion
        self.records = records
        self.weakKeyCodes = weakKeyCodes
        self.totalPracticeSeconds = totalPracticeSeconds
    }
}
