import Foundation

/// 屏幕键盘上的一个键：物理键码 + 相对宽度（1 为标准键宽）。
struct KeyboardKey: Identifiable, Equatable, Sendable {
    let keyCode: UInt16
    let width: Double

    var id: UInt16 { keyCode }

    init(_ keyCode: UInt16, width: Double = 1) {
        self.keyCode = keyCode
        self.width = width
    }
}

/// ANSI 键位的固定几何。键码是物理位置，因此 AZERTY / QWERTZ 布局下
/// 手指分区依然正确，只是键帽上显示的字符由当前布局决定。
enum KeyboardGeometry {
    static let rows: [[KeyboardKey]] = [
        [
            KeyboardKey(18), KeyboardKey(19), KeyboardKey(20), KeyboardKey(21),
            KeyboardKey(23), KeyboardKey(22), KeyboardKey(26), KeyboardKey(28),
            KeyboardKey(25), KeyboardKey(29), KeyboardKey(27), KeyboardKey(24),
            KeyboardKey(51, width: 1.5)
        ],
        [
            KeyboardKey(48, width: 1.5), KeyboardKey(12), KeyboardKey(13), KeyboardKey(14),
            KeyboardKey(15), KeyboardKey(17), KeyboardKey(16), KeyboardKey(32),
            KeyboardKey(34), KeyboardKey(31), KeyboardKey(35), KeyboardKey(33),
            KeyboardKey(30), KeyboardKey(42, width: 1.5)
        ],
        [
            KeyboardKey(57, width: 1.75), KeyboardKey(0), KeyboardKey(1), KeyboardKey(2),
            KeyboardKey(3), KeyboardKey(5), KeyboardKey(4), KeyboardKey(38),
            KeyboardKey(40), KeyboardKey(37), KeyboardKey(41), KeyboardKey(39),
            KeyboardKey(36, width: 1.75)
        ],
        [
            KeyboardKey(56, width: 2.25), KeyboardKey(6), KeyboardKey(7), KeyboardKey(8),
            KeyboardKey(9), KeyboardKey(11), KeyboardKey(45), KeyboardKey(46),
            KeyboardKey(43), KeyboardKey(47), KeyboardKey(44), KeyboardKey(60, width: 2.75)
        ],
        [
            KeyboardKey(49, width: 6)
        ]
    ]

    /// 课程与练习用到的全部键位。
    static let printableKeyCodes: [UInt16] = {
        let modifiers: Set<UInt16> = [48, 57, 56, 60, 51, 36]
        let all: [UInt16] = rows.flatMap { row in row.map { $0.keyCode } }
        return all.filter { keyCode in !modifiers.contains(keyCode) }
    }()
}
