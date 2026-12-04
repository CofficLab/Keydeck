import Foundation
import Testing
@testable import PluginKeyTyping

@Suite("KeyboardLayout")
struct KeyboardLayoutTests {
    private let layout = TestLayout.qwerty

    @Test("字符与按键互相反查")
    func roundTrip() throws {
        let stroke = try #require(layout.stroke(for: "a"))
        #expect(stroke == KeyStroke(keyCode: 0, requiresShift: false))
        #expect(layout.character(for: stroke) == "a")

        let shifted = try #require(layout.stroke(for: "A"))
        #expect(shifted == KeyStroke(keyCode: 0, requiresShift: true))
        #expect(layout.character(for: shifted) == "A")
    }

    @Test("布局里没有的字符查不到按键")
    func unknownCharacter() {
        #expect(layout.stroke(for: "中") == nil)
    }

    @Test("Caps Lock 只翻转字母键")
    func capsLockOnlyFlipsLetters() {
        #expect(layout.effectiveShift(for: 0, shift: false, capsLock: true))
        #expect(!layout.effectiveShift(for: 0, shift: true, capsLock: true))
        #expect(!layout.effectiveShift(for: 0, shift: false, capsLock: false))
        #expect(layout.effectiveShift(for: 0, shift: true, capsLock: false))

        // 数字键与符号键不受 Caps Lock 影响。
        #expect(!layout.effectiveShift(for: 18, shift: false, capsLock: true))
        #expect(layout.effectiveShift(for: 18, shift: true, capsLock: true))
    }

    @Test("系统 ABC 布局的 Shift 字符正确")
    func systemLayoutShiftCharacters() throws {
        let system = try #require(KeyboardLayoutService.layout(withID: "com.apple.keylayout.ABC"))
        #expect(system.character(for: KeyStroke(keyCode: 0)) == "a")
        #expect(system.character(for: KeyStroke(keyCode: 0, requiresShift: true)) == "A")
        #expect(system.character(for: KeyStroke(keyCode: 49)) == " ")
        #expect(system.character(for: KeyStroke(keyCode: 18, requiresShift: true)) == "!")
        #expect(system.stroke(for: "Z") == KeyStroke(keyCode: 6, requiresShift: true))
    }
}

@Suite("Finger")
struct FingerTests {
    @Test("基准键位由对应手指负责")
    func homeRowFingers() {
        #expect(Finger.finger(forKeyCode: 0) == .leftPinky)
        #expect(Finger.finger(forKeyCode: 1) == .leftRing)
        #expect(Finger.finger(forKeyCode: 2) == .leftMiddle)
        #expect(Finger.finger(forKeyCode: 3) == .leftIndex)
        #expect(Finger.finger(forKeyCode: 38) == .rightIndex)
        #expect(Finger.finger(forKeyCode: 40) == .rightMiddle)
        #expect(Finger.finger(forKeyCode: 37) == .rightRing)
        #expect(Finger.finger(forKeyCode: 41) == .rightPinky)
        #expect(Finger.finger(forKeyCode: 49) == .thumb)
    }

    @Test("每个可打印键位都有归属")
    func everyPrintableKeyHasAFinger() {
        for keyCode in KeyboardGeometry.printableKeyCodes {
            #expect(Finger.allCases.contains(Finger.finger(forKeyCode: keyCode)))
        }
    }
}
