import Foundation
import Testing
@testable import PluginKeyTyping

@Suite("SeededGenerator")
struct SeededGeneratorTests {
    @Test("同一种子产生同一序列")
    func deterministic() {
        var first = SeededGenerator(seed: "home-fj")
        var second = SeededGenerator(seed: "home-fj")
        for _ in 0..<32 {
            #expect(first.next() == second.next())
        }
    }

    @Test("不同种子产生不同序列")
    func differsBySeed() {
        var first = SeededGenerator(seed: "home-fj")
        var second = SeededGenerator(seed: "home-dk")
        let a = (0..<16).map { _ in first.next() }
        let b = (0..<16).map { _ in second.next() }
        #expect(a != b)
    }
}

@Suite("Curriculum")
struct CurriculumTests {
    private let layout = TestLayout.qwerty

    @Test("每节课的按键数等于目标长度")
    func strokeCountMatches() {
        for course in Curriculum.courses {
            for lesson in course.lessons {
                let strokes = Curriculum.strokes(for: lesson, layout: layout)
                #expect(strokes.count == lesson.strokeCount, "\(lesson.id)")
            }
        }
    }

    @Test("同一节课每次生成的文本完全一致")
    func deterministicPerLesson() {
        for course in Curriculum.courses {
            for lesson in course.lessons {
                #expect(
                    Curriculum.strokes(for: lesson, layout: layout)
                        == Curriculum.strokes(for: lesson, layout: layout),
                    "\(lesson.id)"
                )
            }
        }
    }

    @Test("键位练习只出现本课可用键位")
    func keyDrillStaysInsideLesson() {
        for course in Curriculum.courses {
            for lesson in course.lessons where lesson.kind == .keys {
                let allowed = Set(lesson.availableKeyCodes + [49])
                let used = Set(Curriculum.strokes(for: lesson, layout: layout).map(\.keyCode))
                #expect(used.isSubset(of: allowed), "\(lesson.id)")
            }
        }
    }

    @Test("单词练习只用能敲出的词")
    func wordLessonsStayInsideLesson() {
        for course in Curriculum.courses {
            for lesson in course.lessons where lesson.kind == .words {
                let allowed = Set(lesson.availableKeyCodes + [49])
                let strokes = Curriculum.strokes(for: lesson, layout: layout)
                #expect(strokes.allSatisfy { allowed.contains($0.keyCode) && !$0.requiresShift }, "\(lesson.id)")
            }
        }
    }

    @Test("单词练习有足够的可用词")
    func wordLessonsHaveEnoughWords() {
        for course in Curriculum.courses {
            for lesson in course.lessons where lesson.kind == .words {
                let words = Curriculum.words(usableWith: lesson.availableKeyCodes, layout: layout)
                #expect(words.count >= 10, "\(lesson.id) 只有 \(words.count) 个词")
            }
        }
    }

    @Test("课程 id 与小节 id 全局唯一")
    func identifiersAreUnique() {
        let courseIDs = Curriculum.courses.map(\.id)
        #expect(Set(courseIDs).count == courseIDs.count)

        let lessonIDs = Curriculum.courses.flatMap(\.lessons).map(\.id)
        #expect(Set(lessonIDs).count == lessonIDs.count)
    }

    @Test("基准键位课覆盖全部基准键")
    func homeRowLessonCoversHomeRow() throws {
        let lesson = try #require(Curriculum.courses[0].lessons.first { $0.id == "home-all" })
        let used = Set(Curriculum.strokes(for: lesson, layout: layout).map(\.keyCode))
        #expect(Set(Curriculum.homeRow).isSubset(of: used))
    }
}
