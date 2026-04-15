import Foundation

protocol LevelTestRepositoryProtocol {
    func fetchQuestions() async throws -> [LevelTestQuestion]
}
