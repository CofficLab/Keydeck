import AppKit
import Carbon.HIToolbox
import Foundation

/// 一个键位在当前布局下的两个字符。
struct KeyCharacters: Equatable, Sendable {
    let normal: String
    let shifted: String

    func character(requiresShift: Bool) -> String {
        requiresShift ? shifted : normal
    }
}

/// 当前键盘布局的字符映射。
///
/// 只用于「显示」：屏幕上要敲的字符、屏幕键盘的键帽。判定始终走物理键码，
/// 所以输入法、死键、布局差异都不会影响对错统计。
struct KeyboardLayout: Equatable, Sendable {
    let identifier: String
    let localizedName: String
    let characters: [UInt16: KeyCharacters]

    func character(for stroke: KeyStroke) -> String {
        characters[stroke.keyCode]?.character(requiresShift: stroke.requiresShift) ?? ""
    }

    /// Caps Lock 只翻转字母键的 Shift 语义，其余键位保持原样。
    func effectiveShift(for keyCode: UInt16, shift: Bool, capsLock: Bool) -> Bool {
        guard let pair = characters[keyCode], isLetterPair(pair) else { return shift }
        return shift != capsLock
    }

    private func isLetterPair(_ pair: KeyCharacters) -> Bool {
        guard pair.normal.count == 1, pair.shifted.count == 1,
              let lower = pair.normal.first, let upper = pair.shifted.first
        else { return false }
        return lower.isLowercase && upper.isUppercase
    }

    /// 反查字符对应的按键，用于把单词 / 句子翻译成按键序列。
    func stroke(for character: Character) -> KeyStroke? {
        for (keyCode, pair) in characters {
            if pair.normal == String(character) {
                return KeyStroke(keyCode: keyCode, requiresShift: false)
            }
        }
        for (keyCode, pair) in characters {
            if pair.shifted == String(character) {
                return KeyStroke(keyCode: keyCode, requiresShift: true)
            }
        }
        return nil
    }
}

/// 读取系统键盘布局。
enum KeyboardLayoutService {
    /// 当前布局；若当前输入源没有 Unicode 布局数据（例如中文输入法），回退到 ASCII 布局。
    static func current() -> KeyboardLayout? {
        if let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
           let layout = makeLayout(from: source) {
            return layout
        }
        if let source = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue(),
           let layout = makeLayout(from: source) {
            return layout
        }
        return nil
    }

    /// 按输入源 id 取指定布局，测试用它锁定 ABC 布局。
    static func layout(withID identifier: String) -> KeyboardLayout? {
        let filter = [kTISPropertyInputSourceID as String: identifier] as CFDictionary
        guard let list = TISCreateInputSourceList(filter, false)?.takeRetainedValue() as? [TISInputSource],
              let source = list.first
        else { return nil }
        return makeLayout(from: source)
    }

    // MARK: - Private

    private static func makeLayout(from source: TISInputSource) -> KeyboardLayout? {
        guard let data = unicodeLayoutData(for: source) else { return nil }
        var characters: [UInt16: KeyCharacters] = [:]
        for keyCode in KeyboardGeometry.printableKeyCodes {
            characters[keyCode] = KeyCharacters(
                normal: translate(data: data, keyCode: keyCode, requiresShift: false),
                shifted: translate(data: data, keyCode: keyCode, requiresShift: true)
            )
        }
        return KeyboardLayout(
            identifier: stringProperty(source, kTISPropertyInputSourceID) ?? "",
            localizedName: stringProperty(source, kTISPropertyLocalizedName) ?? "",
            characters: characters
        )
    }

    private static func unicodeLayoutData(for source: TISInputSource) -> Data? {
        guard let pointer = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else { return nil }
        return Unmanaged<CFData>.fromOpaque(pointer).takeUnretainedValue() as Data
    }

    private static func stringProperty(_ source: TISInputSource, _ key: CFString!) -> String? {
        guard let pointer = TISGetInputSourceProperty(source, key) else { return nil }
        return Unmanaged<CFString>.fromOpaque(pointer).takeUnretainedValue() as String
    }

    private static func translate(data: Data, keyCode: UInt16, requiresShift: Bool) -> String {
        var deadKeyState: UInt32 = 0
        var length = 0
        var buffer = [UniChar](repeating: 0, count: 8)
        let status = data.withUnsafeBytes { raw -> OSStatus in
            guard let base = raw.baseAddress else { return OSStatus(-1) }
            let layout = base.assumingMemoryBound(to: UCKeyboardLayout.self)
            return UCKeyTranslate(
                layout,
                keyCode,
                UInt16(kUCKeyActionDown),
                modifierKeyState(requiresShift: requiresShift),
                UInt32(LMGetKbdType()),
                OptionBits(0),
                &deadKeyState,
                buffer.count,
                &length,
                &buffer
            )
        }
        guard status == noErr, length > 0 else { return "" }
        return String(utf16CodeUnits: buffer, count: length)
    }

    /// Carbon 的 modifier key state 与 `NSEvent.ModifierFlags` 右移 16 位后的取值一致。
    private static func modifierKeyState(requiresShift: Bool) -> UInt32 {
        let flags: NSEvent.ModifierFlags = requiresShift ? .shift : []
        return UInt32((flags.rawValue >> 16) & 0xFF)
    }
}
