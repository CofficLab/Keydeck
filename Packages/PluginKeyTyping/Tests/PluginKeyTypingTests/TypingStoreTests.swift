import Foundation
import Testing
@testable import PluginKeyTyping

@Suite("TypingStore")
struct TypingStoreTests {
    private func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent("keydeck-tests-\(UUID().uuidString)", isDirectory: true)
    }

    @Test("没有存档时返回 nil")
    func missingFile() throws {
        let store = FileTypingStore(directory: temporaryDirectory())
        #expect(try store.load() == nil)
    }

    @Test("写入后能原样读回")
    func roundTrip() throws {
        let directory = temporaryDirectory()
        let store = FileTypingStore(directory: directory)
        let snapshot = TypingSnapshot(
            records: ["home-fj": LessonRecord(attempts: 2, bestWordsPerMinute: 31.5, bestAccuracy: 0.94)],
            weakKeyCodes: ["38": 3],
            totalPracticeSeconds: 120
        )

        try store.save(snapshot)
        #expect(try store.load() == snapshot)

        try? FileManager.default.removeItem(at: directory)
    }

    @Test("写入时会自动创建中间目录")
    func createsIntermediateDirectories() throws {
        let directory = temporaryDirectory().appendingPathComponent("nested/ deeper", isDirectory: true)
        let store = FileTypingStore(directory: directory)
        try store.save(TypingSnapshot())
        #expect(FileManager.default.fileExists(atPath: store.fileURL.path))

        try? FileManager.default.removeItem(at: directory.deletingLastPathComponent())
    }
}
