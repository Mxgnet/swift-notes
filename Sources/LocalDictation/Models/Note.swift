import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date

    init(content: String = "") {
        self.id = UUID()
        self.content = content
        self.title = Self.titleFrom(content) ?? "Untitled note"
        self.createdAt = .now
        self.updatedAt = .now
    }

    func update(content: String) {
        self.content = content
        self.title = Self.titleFrom(content) ?? "Untitled note"
        self.updatedAt = .now
    }

    static func titleFrom(_ content: String) -> String? {
        content
            .components(separatedBy: .newlines)
            .first { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .map { String($0.prefix(60)) }
    }
}
