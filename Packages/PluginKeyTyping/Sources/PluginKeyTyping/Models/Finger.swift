import Foundation

/// 盲打指法：每个物理键位固定对应一根手指。
enum Finger: String, CaseIterable, Sendable {
    case leftPinky
    case leftRing
    case leftMiddle
    case leftIndex
    case rightIndex
    case rightMiddle
    case rightRing
    case rightPinky
    case thumb

    /// 按物理键位返回标准指法，与键盘布局无关。
    static func finger(forKeyCode keyCode: UInt16) -> Finger {
        switch keyCode {
        case 0, 12, 6, 18, 19, 48, 57, 56:
            // A Q Z 1 2 Tab Caps 左 Shift
            return .leftPinky
        case 1, 13, 7, 20:
            // S W X 3
            return .leftRing
        case 2, 14, 8, 21:
            // D E C 4
            return .leftMiddle
        case 3, 15, 9, 5, 17, 11, 23, 22:
            // F R V G T B 5 6
            return .leftIndex
        case 4, 16, 45, 38, 32, 46, 26, 28:
            // H Y N J U M 7 8
            return .rightIndex
        case 40, 34, 43, 25:
            // K I , 9
            return .rightMiddle
        case 37, 31, 47, 29:
            // L O . 0
            return .rightRing
        case 41, 35, 44, 39, 33, 30, 42, 27, 24, 36, 51, 60:
            // ; P / ' [ ] \ - = Return Delete 右 Shift
            return .rightPinky
        case 49:
            return .thumb
        default:
            return .rightPinky
        }
    }
}
