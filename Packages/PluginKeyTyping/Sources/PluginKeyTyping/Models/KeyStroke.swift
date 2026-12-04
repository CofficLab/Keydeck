import Foundation

/// 一次物理按键。
///
/// 判定完全基于虚拟键码（物理键位），因此与当前输入法、键盘布局无关：
/// 中文输入法激活或死键状态下依然能正确判定对错，字符只用于显示。
struct KeyStroke: Equatable, Hashable, Sendable, Codable {
    var keyCode: UInt16
    var requiresShift: Bool

    init(keyCode: UInt16, requiresShift: Bool = false) {
        self.keyCode = keyCode
        self.requiresShift = requiresShift
    }

    static let space = KeyStroke(keyCode: 49)
    static let backspace = KeyStroke(keyCode: 51)
}
