import Foundation
import SwiftData

@MainActor
final class LocalLearningRecordRepository: LearningRecordRepositoryProtocol {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchRecent(limit: Int) async throws -> [LearningRecord] {
        var descriptor = FetchDescriptor<LearningRecordModel>(
            sortBy: [SortDescriptor(\LearningRecordModel.date, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return try context.fetch(descriptor).map { $0.toDomain() }
    }

    func seedSampleIfNeeded() async throws {
        let descriptor = FetchDescriptor<LearningRecordModel>()
        if try context.fetch(descriptor).isEmpty {
            context.insert(
                LearningRecordModel(
                    date: Date().addingTimeInterval(-86_400),
                    studiedWordCount: 10,
                    correctCount: 8,
                    incorrectCount: 2,
                    earnedXP: 80,
                    earnedCoins: 8,
                    studyLevel: StudyLevel.beginner.rawValue
                )
            )
            context.insert(
                LearningRecordModel(
                    date: Date(),
                    studiedWordCount: 12,
                    correctCount: 10,
                    incorrectCount: 2,
                    earnedXP: 95,
                    earnedCoins: 10,
                    studyLevel: StudyLevel.beginner.rawValue
                )
            )
            try context.save()
        }
    }

    func appendRecord(_ record: LearningRecord) async throws {
        context.insert(
            LearningRecordModel(
                id: record.id,
                date: record.date,
                studiedWordCount: record.studiedWordCount,
                correctCount: record.correctCount,
                incorrectCount: record.incorrectCount,
                earnedXP: record.earnedXP,
                earnedCoins: record.earnedCoins,
                studyLevel: record.studyLevel.rawValue
            )
        )
        try context.save()
    }
}
