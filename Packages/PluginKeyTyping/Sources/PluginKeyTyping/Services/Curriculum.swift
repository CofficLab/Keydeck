import Foundation

/// 课程表与练习文本生成。
///
/// 课程按物理键码定义，因此同一套课程在任何拉丁布局（QWERTY / AZERTY / QWERTZ）下
/// 都成立：键位与指法不变，只是键帽上显示的字符随布局变化。
enum Curriculum {
    static let courses: [TypingCourse] = [
        TypingCourse(id: "home-row", titleKey: "Home Row", lessons: [
            TypingLesson(id: "home-fj", titleKey: "F and J", kind: .keys, newKeyCodes: [3, 38], strokeCount: 80),
            TypingLesson(id: "home-dk", titleKey: "D and K", kind: .keys, newKeyCodes: [2, 40], strokeCount: 80),
            TypingLesson(id: "home-sl", titleKey: "S and L", kind: .keys, newKeyCodes: [1, 37], strokeCount: 80),
            TypingLesson(id: "home-a;", titleKey: "A and ;", kind: .keys, newKeyCodes: [0, 41], strokeCount: 80),
            TypingLesson(id: "home-all", titleKey: "Whole Home Row", kind: .keys, newKeyCodes: homeRow, strokeCount: 120),
            TypingLesson(id: "home-words", titleKey: "Home Row Words", kind: .words, newKeyCodes: homeRow, strokeCount: 120)
        ]),
        TypingCourse(id: "top-row", titleKey: "Top Row", lessons: [
            TypingLesson(id: "top-ru", titleKey: "R and U", kind: .keys, newKeyCodes: [15, 32], strokeCount: 80),
            TypingLesson(id: "top-ei", titleKey: "E and I", kind: .keys, newKeyCodes: [14, 34], strokeCount: 80),
            TypingLesson(id: "top-wo", titleKey: "W and O", kind: .keys, newKeyCodes: [13, 31], strokeCount: 80),
            TypingLesson(id: "top-qp", titleKey: "Q and P", kind: .keys, newKeyCodes: [12, 35], strokeCount: 80),
            TypingLesson(id: "top-ty", titleKey: "T and Y", kind: .keys, newKeyCodes: [17, 16], strokeCount: 80),
            TypingLesson(id: "top-all", titleKey: "Whole Top Row", kind: .keys, newKeyCodes: topRow, availableKeyCodes: homeRow + topRow, strokeCount: 140),
            TypingLesson(id: "top-words", titleKey: "Top Row Words", kind: .words, newKeyCodes: topRow, availableKeyCodes: homeRow + topRow, strokeCount: 140)
        ]),
        TypingCourse(id: "bottom-row", titleKey: "Bottom Row", lessons: [
            TypingLesson(id: "bottom-vm", titleKey: "V and M", kind: .keys, newKeyCodes: [9, 46], strokeCount: 80),
            TypingLesson(id: "bottom-c,", titleKey: "C and ,", kind: .keys, newKeyCodes: [8, 43], strokeCount: 80),
            TypingLesson(id: "bottom-x.", titleKey: "X and .", kind: .keys, newKeyCodes: [7, 47], strokeCount: 80),
            TypingLesson(id: "bottom-z/", titleKey: "Z and /", kind: .keys, newKeyCodes: [6, 44], strokeCount: 80),
            TypingLesson(id: "bottom-bn", titleKey: "B and N", kind: .keys, newKeyCodes: [11, 45], strokeCount: 80),
            TypingLesson(id: "bottom-all", titleKey: "Whole Bottom Row", kind: .keys, newKeyCodes: bottomRow, availableKeyCodes: letters, strokeCount: 160),
            TypingLesson(id: "bottom-words", titleKey: "Bottom Row Words", kind: .words, newKeyCodes: bottomRow, availableKeyCodes: letters, strokeCount: 160)
        ]),
        TypingCourse(id: "numbers", titleKey: "Numbers and Symbols", lessons: [
            TypingLesson(id: "num-10", titleKey: "1 and 0", kind: .keys, newKeyCodes: [18, 29], strokeCount: 80),
            TypingLesson(id: "num-29", titleKey: "2 and 9", kind: .keys, newKeyCodes: [19, 25], strokeCount: 80),
            TypingLesson(id: "num-37", titleKey: "3 and 7", kind: .keys, newKeyCodes: [20, 26], strokeCount: 80),
            TypingLesson(id: "num-48", titleKey: "4 and 8", kind: .keys, newKeyCodes: [21, 28], strokeCount: 80),
            TypingLesson(id: "num-56", titleKey: "5 and 6", kind: .keys, newKeyCodes: [23, 22], strokeCount: 80),
            TypingLesson(id: "num-symbols", titleKey: "- and =", kind: .keys, newKeyCodes: [27, 24], strokeCount: 80),
            TypingLesson(id: "num-all", titleKey: "Whole Number Row", kind: .keys, newKeyCodes: numberRow, availableKeyCodes: letters + numberRow, strokeCount: 160)
        ]),
        TypingCourse(id: "full-keyboard", titleKey: "Full Keyboard", lessons: [
            TypingLesson(id: "full-keys", titleKey: "Every Key", kind: .keys, newKeyCodes: letters + numberRow, strokeCount: 180),
            TypingLesson(id: "full-words", titleKey: "Common Words", kind: .words, newKeyCodes: letters, strokeCount: 200),
            TypingLesson(id: "full-sentences", titleKey: "Sentences", kind: .sentences, newKeyCodes: letters, strokeCount: 220)
        ])
    ]

    /// 生成一节课的按键序列。
    static func strokes(for lesson: TypingLesson, layout: KeyboardLayout) -> [KeyStroke] {
        switch lesson.kind {
        case .keys:
            return keyDrill(keyCodes: lesson.availableKeyCodes, count: lesson.strokeCount, seed: lesson.id)
        case .words:
            let usable = words(usableWith: lesson.availableKeyCodes, layout: layout)
            guard !usable.isEmpty else {
                return keyDrill(keyCodes: lesson.availableKeyCodes, count: lesson.strokeCount, seed: lesson.id)
            }
            return textStrokes(pieces: usable, layout: layout, count: lesson.strokeCount, seed: lesson.id)
        case .sentences:
            let usable = sentences(usableWith: layout)
            guard !usable.isEmpty else {
                return keyDrill(keyCodes: lesson.availableKeyCodes, count: lesson.strokeCount, seed: lesson.id)
            }
            return textStrokes(pieces: usable, layout: layout, count: lesson.strokeCount, seed: lesson.id)
        }
    }

    // MARK: - 键位分组

    static let homeRow: [UInt16] = [0, 1, 2, 3, 38, 40, 37, 41]
    static let topRow: [UInt16] = [12, 13, 14, 15, 17, 16, 32, 34, 31, 35]
    static let bottomRow: [UInt16] = [6, 7, 8, 9, 11, 45, 46, 43, 47, 44]
    static let numberRow: [UInt16] = [18, 19, 20, 21, 23, 22, 26, 28, 25, 29, 27, 24]
    static let letters: [UInt16] = homeRow + topRow + bottomRow

    // MARK: - 生成

    /// 键位练习：五个一组，组间敲空格。
    private static func keyDrill(keyCodes: [UInt16], count: Int, seed: String) -> [KeyStroke] {
        let pool = keyCodes.isEmpty ? homeRow : keyCodes
        var generator = SeededGenerator(seed: seed)
        var strokes: [KeyStroke] = []
        while strokes.count < count {
            for _ in 0..<5 where strokes.count < count {
                let keyCode = pool[Int(generator.next() % UInt64(pool.count))]
                strokes.append(KeyStroke(keyCode: keyCode))
            }
            if strokes.count < count { strokes.append(.space) }
        }
        return strokes
    }

    /// 文本练习：把词 / 句子按空格拼起来，截到目标长度。
    private static func textStrokes(
        pieces: [String],
        layout: KeyboardLayout,
        count: Int,
        seed: String
    ) -> [KeyStroke] {
        var generator = SeededGenerator(seed: seed)
        var strokes: [KeyStroke] = []
        var lastIndex = -1
        while strokes.count < count {
            var index = Int(generator.next() % UInt64(pieces.count))
            if pieces.count > 1 && index == lastIndex {
                index = (index + 1) % pieces.count
            }
            lastIndex = index
            for character in pieces[index] {
                guard let stroke = layout.stroke(for: character) else { continue }
                strokes.append(stroke)
                if strokes.count >= count { break }
            }
            if strokes.count < count { strokes.append(.space) }
        }
        return strokes
    }

    /// 能用给定键位敲出的单词。
    static func words(usableWith keyCodes: [UInt16], layout: KeyboardLayout) -> [String] {
        let allowed = Set(keyCodes)
        return (homeRowWordList + wordList).filter { word in
            word.allSatisfy { character in
                guard let stroke = layout.stroke(for: character) else { return false }
                return allowed.contains(stroke.keyCode) && !stroke.requiresShift
            }
        }
    }

    /// 只能用基准键位敲出的单词，供最开始的单词课使用。
    static let homeRowWordList: [String] = [
        "add", "adds", "alaska", "alfalfa", "ask", "asks", "dad", "dads", "fad", "fads",
        "fall", "falls", "flask", "flasks", "lad", "lads", "lass", "sad", "salad", "salads"
    ]

    private static func sentences(usableWith layout: KeyboardLayout) -> [String] {
        sentenceList.filter { sentence in
            sentence.allSatisfy { layout.stroke(for: $0) != nil }
        }
    }

    // MARK: - 语料

    /// 常用英文单词（纯小写、无标点）。
    static let wordList: [String] = [
        "the", "be", "of", "and", "a", "to", "in", "he", "have", "it", "that", "for", "they", "with", "as",
        "not", "on", "she", "at", "by", "this", "we", "you", "do", "but", "from", "or", "which", "one",
        "would", "all", "will", "there", "say", "who", "make", "when", "can", "more", "if", "no", "man",
        "out", "other", "so", "what", "time", "up", "go", "about", "than", "into", "could", "state", "only",
        "new", "year", "some", "take", "come", "these", "know", "see", "use", "get", "like", "then", "first",
        "any", "work", "now", "may", "such", "give", "over", "think", "most", "even", "find", "day", "also",
        "after", "way", "many", "must", "look", "before", "great", "back", "through", "long", "where", "much",
        "should", "well", "people", "down", "own", "just", "because", "good", "each", "those", "feel", "seem",
        "how", "high", "too", "place", "little", "world", "very", "still", "hand", "old", "life", "tell",
        "write", "become", "here", "show", "house", "both", "between", "need", "mean", "call", "develop",
        "under", "last", "right", "move", "thing", "general", "never", "same", "another", "begin", "while",
        "number", "part", "turn", "real", "leave", "might", "want", "point", "form", "off", "child", "few",
        "small", "since", "against", "ask", "late", "home", "interest", "large", "person", "end", "open",
        "public", "follow", "during", "present", "without", "again", "hold", "govern", "around", "possible",
        "head", "consider", "word", "program", "problem", "however", "lead", "system", "order", "plan",
        "keep", "face", "group", "play", "stand", "increase", "early", "course", "change", "help", "line",
        "side", "water", "room", "form", "fact", "light", "voice", "street", "money", "story", "young",
        "book", "paper", "music", "sound", "river", "month", "night", "table", "field", "value", "level",
        "learn", "type", "speed", "finger", "key", "home", "row", "skill", "practice", "daily", "focus",
        "steady", "rhythm", "accurate", "screen", "hands", "quiet", "clear", "simple", "modern", "design"
    ]

    /// 练习句子（含大写与标点，用来练 Shift）。
    static let sentenceList: [String] = [
        "The quick brown fox jumps over the lazy dog.",
        "Practice makes progress, not perfection.",
        "Keep your fingers on the home row and let them travel.",
        "Speed comes from accuracy, so slow down first.",
        "Every key you learn today becomes muscle memory tomorrow.",
        "A steady rhythm beats a fast and messy start.",
        "Look at the screen, not at your hands.",
        "Small daily sessions build lasting skills.",
        "Accuracy first, speed second, comfort always.",
        "Your hands already know the way, so trust them."
    ]
}
