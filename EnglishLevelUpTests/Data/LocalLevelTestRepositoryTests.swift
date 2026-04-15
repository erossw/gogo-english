import XCTest
@testable import EnglishLevelUp

final class LocalLevelTestRepositoryTests: XCTestCase {
    func testLevelTestQuestionsFileExistsAndDecodes() throws {
        let currentFileURL = URL(fileURLWithPath: #filePath)
        let repoRoot = currentFileURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let jsonURL = repoRoot
            .appendingPathComponent("EnglishLevelUp")
            .appendingPathComponent("Resources")
            .appendingPathComponent("Content")
            .appendingPathComponent("level_test_questions.json")

        XCTAssertTrue(FileManager.default.fileExists(atPath: jsonURL.path))

        let data = try Data(contentsOf: jsonURL)
        let decoded = try JSONDecoder().decode([LevelTestQuestion].self, from: data)
        XCTAssertGreaterThanOrEqual(decoded.count, 10)
    }
}
