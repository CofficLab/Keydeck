import Foundation

/// 本地存储能力。首版只实现文件存储，同步能力留到后续版本。
protocol TypingStoring: Sendable {
    /// 读取已保存的进度；没有任何存档时返回 nil。
    func load() throws -> TypingSnapshot?
    func save(_ snapshot: TypingSnapshot) throws
}

/// 把进度存成单个 JSON 文件。
struct FileTypingStore: TypingStoring {
    let fileURL: URL

    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    /// 默认位置：`<directory>/typing.json`。
    init(directory: URL) {
        self.init(fileURL: directory.appendingPathComponent("typing.json", isDirectory: false))
    }

    func load() throws -> TypingSnapshot? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode(TypingSnapshot.self, from: data)
    }

    func save(_ snapshot: TypingSnapshot) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(snapshot)
        try data.write(to: fileURL, options: .atomic)
    }
}
