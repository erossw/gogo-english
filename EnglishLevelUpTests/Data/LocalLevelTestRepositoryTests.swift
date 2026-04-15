import XCTest
@testable import EnglishLevelUp

final class LocalLevelTestRepositoryTests: XCTestCase {
    func testDecodeSampleQuestionFromEmbeddedJSON() throws {
        let json = """
        [
          {
            "id": "lt_001",
            "question": "sample?",
            "options": ["a", "b", "c", "d"],
            "answer": "a",
            "difficulty": "beginner"
          }
        ]
        """
        let data = try XCTUnwrap(json.data(using: .utf8))
        let decoded = try JSONDecoder().decode([LevelTestQuestion].self, from: data)
        XCTAssertEqual(decoded.count, 1)
        XCTAssertEqual(decoded.first?.difficulty, .beginner)
    }
}
