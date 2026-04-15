import Foundation

protocol LearningRecordRepositoryProtocol {
    func fetchRecent(limit: Int) async throws -> [LearningRecord]
    func seedSampleIfNeeded() async throws
}
