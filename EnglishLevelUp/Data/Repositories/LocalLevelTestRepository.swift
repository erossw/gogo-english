import Foundation

final class LocalLevelTestRepository: LevelTestRepositoryProtocol {
    func fetchQuestions() async throws -> [LevelTestQuestion] {
        let fileName = "level_test_questions"
        let data: Data

        if let url = Bundle.main.url(forResource: fileName, withExtension: "json") {
            data = try Data(contentsOf: url)
        } else if let url = Bundle.main.url(forResource: fileName, withExtension: "json", subdirectory: "Resources/Content") {
            data = try Data(contentsOf: url)
        } else {
            throw AppError.contentLoadFailed(fileName)
        }

        return try JSONDecoder().decode([LevelTestQuestion].self, from: data)
    }
}
