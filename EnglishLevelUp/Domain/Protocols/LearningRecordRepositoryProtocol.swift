import Foundation

protocol LearningRecordRepositoryProtocol {
    func fetchRecent(limit: Int) async throws -> [LearningRecord]
    func seedSampleIfNeeded() async throws
    func appendRecord(_ record: LearningRecord) async throws
}
