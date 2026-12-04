import Foundation

/// 课程内容的生成方式。
enum LessonKind: String, Codable, Sendable {
    /// 只练本课新键位，按键位序列反复敲。
    case keys
    /// 用本课键位能拼出的真实单词。
    case words
    /// 完整句子，覆盖全键盘。
    case sentences
}

/// 一节课：本课引入的物理键位 + 内容类型 + 目标长度。
struct TypingLesson: Identifiable, Equatable, Sendable {
    let id: String
    /// 本地化键，标题与说明都从这里取。
    let titleKey: String
    let kind: LessonKind
    /// 本课新引入的键位（物理键码）。
    let newKeyCodes: [UInt16]
    /// 生成练习文本时的可用键位；为空表示只用 `newKeyCodes`。
    let availableKeyCodes: [UInt16]
    /// 目标按键数。
    let strokeCount: Int

    init(
        id: String,
        titleKey: String,
        kind: LessonKind,
        newKeyCodes: [UInt16],
        availableKeyCodes: [UInt16]? = nil,
        strokeCount: Int = 120
    ) {
        self.id = id
        self.titleKey = titleKey
        self.kind = kind
        self.newKeyCodes = newKeyCodes
        self.availableKeyCodes = availableKeyCodes ?? newKeyCodes
        self.strokeCount = strokeCount
    }
}

/// 一个阶段：若干节递进的课。
struct TypingCourse: Identifiable, Equatable, Sendable {
    let id: String
    let titleKey: String
    let lessons: [TypingLesson]
}
