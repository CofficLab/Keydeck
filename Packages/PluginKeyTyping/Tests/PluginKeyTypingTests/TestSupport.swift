import Foundation
@testable import PluginKeyTyping

/// 合成一份 US QWERTY 布局，让课程与引擎测试不依赖宿主机当前的输入源。
enum TestLayout {
    static let qwerty: KeyboardLayout = {
        var characters: [UInt16: KeyCharacters] = [:]
        for (keyCode, normal, shifted) in table {
            characters[keyCode] = KeyCharacters(normal: normal, shifted: shifted)
        }
        return KeyboardLayout(
            identifier: "test.qwerty",
            localizedName: "Test QWERTY",
            characters: characters
        )
    }()

    private static let table: [(UInt16, String, String)] = [
        (18, "1", "!"), (19, "2", "@"), (20, "3", "#"), (21, "4", "$"),
        (23, "5", "%"), (22, "6", "^"), (26, "7", "&"), (28, "8", "*"),
        (25, "9", "("), (29, "0", ")"), (27, "-", "_"), (24, "=", "+"),
        (12, "q", "Q"), (13, "w", "W"), (14, "e", "E"), (15, "r", "R"),
        (17, "t", "T"), (16, "y", "Y"), (32, "u", "U"), (34, "i", "I"),
        (31, "o", "O"), (35, "p", "P"), (33, "[", "{"), (30, "]", "}"),
        (42, "\\", "|"),
        (0, "a", "A"), (1, "s", "S"), (2, "d", "D"), (3, "f", "F"),
        (5, "g", "G"), (4, "h", "H"), (38, "j", "J"), (40, "k", "K"),
        (37, "l", "L"), (41, ";", ":"), (39, "'", "\""),
        (6, "z", "Z"), (7, "x", "X"), (8, "c", "C"), (9, "v", "V"),
        (11, "b", "B"), (45, "n", "N"), (46, "m", "M"), (43, ",", "<"),
        (47, ".", ">"), (44, "/", "?"),
        (49, " ", " ")
    ]
}

/// 内存存储，替身 `FileTypingStore`。
final class MemoryTypingStore: TypingStoring, @unchecked Sendable {
    private let initial: TypingSnapshot?
    private(set) var saved: TypingSnapshot?

    init(initial: TypingSnapshot? = nil) {
        self.initial = initial
    }

    func load() throws -> TypingSnapshot? { initial }

    func save(_ snapshot: TypingSnapshot) throws { saved = snapshot }
}
