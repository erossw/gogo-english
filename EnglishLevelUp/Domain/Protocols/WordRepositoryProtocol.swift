import Foundation

protocol WordRepositoryProtocol {
    func fetchWords(level: StudyLevel) async throws -> [Word]
}
