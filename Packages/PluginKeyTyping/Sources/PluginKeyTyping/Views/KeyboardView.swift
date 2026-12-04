import SwiftUI

/// 屏幕键盘：键帽字符取自当前布局，键位与指法分区固定。
struct KeyboardView: View {
    let layout: KeyboardLayout
    let nextStroke: KeyStroke?
    let missedStroke: KeyStroke?
    let showsFingers: Bool

    private let unit: CGFloat = 44
    private let spacing: CGFloat = 5

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(Array(KeyboardGeometry.rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: spacing) {
                    ForEach(row) { key in
                        cell(for: key)
                    }
                }
            }
        }
    }

    private func cell(for key: KeyboardKey) -> some View {
        let isNext = nextStroke?.keyCode == key.keyCode
        let isMissed = missedStroke?.keyCode == key.keyCode
        let needsShift = isNext && (nextStroke?.requiresShift ?? false)

        return ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(background(isNext: isNext, isMissed: isMissed, keyCode: key.keyCode))
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .strokeBorder(border(isNext: isNext, isMissed: isMissed), lineWidth: isNext || isMissed ? 2 : 1)

            VStack(spacing: 1) {
                Text(verbatim: shiftedLabel(for: key.keyCode))
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
                Text(verbatim: normalLabel(for: key.keyCode))
                    .font(.system(size: 13, weight: .medium))
            }
        }
        .frame(width: unit * key.width + spacing * (key.width - 1), height: unit)
        .overlay(alignment: .bottom) {
            if needsShift {
                Text(verbatim: "⇧")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.accentColor)
                    .padding(.bottom, 2)
            }
        }
    }

    // MARK: - 样式

    private func background(isNext: Bool, isMissed: Bool, keyCode: UInt16) -> Color {
        if isNext { return Color.accentColor.opacity(0.28) }
        if isMissed { return Color(hex: "FF453A").opacity(0.24) }
        guard showsFingers else { return Color.adaptive(light: "F2F2F7", dark: "2C2C2E") }
        return fingerColor(Finger.finger(forKeyCode: keyCode)).opacity(0.22)
    }

    private func border(isNext: Bool, isMissed: Bool) -> Color {
        if isNext { return Color.accentColor }
        if isMissed { return Color(hex: "FF453A") }
        return Color.adaptive(light: "D1D1D6", dark: "3A3A3C")
    }

    private func fingerColor(_ finger: Finger) -> Color {
        switch finger {
        case .leftPinky: return Color(hex: "FF6B6B")
        case .leftRing: return Color(hex: "FFA94D")
        case .leftMiddle: return Color(hex: "FFD43B")
        case .leftIndex: return Color(hex: "69DB7C")
        case .rightIndex: return Color(hex: "38D9A9")
        case .rightMiddle: return Color(hex: "4DABF7")
        case .rightRing: return Color(hex: "9775FA")
        case .rightPinky: return Color(hex: "F783AC")
        case .thumb: return Color(hex: "ADB5BD")
        }
    }

    // MARK: - 键帽

    private func normalLabel(for keyCode: UInt16) -> String {
        if let symbol = Self.modifierSymbols[keyCode] { return symbol }
        return layout.character(for: KeyStroke(keyCode: keyCode))
    }

    private func shiftedLabel(for keyCode: UInt16) -> String {
        guard Self.modifierSymbols[keyCode] == nil else { return "" }
        return layout.character(for: KeyStroke(keyCode: keyCode, requiresShift: true))
    }

    private static let modifierSymbols: [UInt16: String] = [
        48: "⇥", 57: "⇪", 56: "⇧", 60: "⇧", 51: "⌫", 36: "↩"
    ]
}
