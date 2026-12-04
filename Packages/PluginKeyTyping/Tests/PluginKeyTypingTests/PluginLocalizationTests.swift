import Foundation
import Testing
@testable import PluginKeyTyping

@Suite("PluginLocalization")
struct PluginLocalizationTests {
    @Test("资源包带上了承诺的三种语言")
    func bundleCarriesShippedLanguages() {
        let localizations = Set(Bundle.module.localizations)
        #expect(localizations.contains("en"))
        #expect(localizations.contains("zh-Hans"))
        #expect(localizations.contains("zh-Hant"))
    }

    @Test("课程标题能取到文案")
    func courseTitlesResolve() {
        for course in Curriculum.courses {
            #expect(!pluginLocalization.string(course.titleKey).isEmpty)
        }
    }
}
