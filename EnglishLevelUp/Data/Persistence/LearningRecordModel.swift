import Foundation
import SwiftData

@Model
final class LearningRecordModel {
    @Attribute(.unique) var id: UUID
    var date: Date
    var studiedWordCount: Int
    var correctCount: Int
    var incorrectCount: Int
    var earnedXP: Int
    var earnedCoins: Int
    var studyLevel: String

    init(
        id: UUID = UUID(),
        date: Date,
        studiedWordCount: Int,
        correctCount: Int,
        incorrectCount: Int,
        earnedXP: Int,
        earnedCoins: Int,
        studyLevel: String
    ) {
        self.id = id
        self.date = date
        self.studiedWordCount = studiedWordCount
        self.correctCount = correctCount
        self.incorrectCount = incorrectCount
        self.earnedXP = earnedXP
        self.earnedCoins = earnedCoins
        self.studyLevel = studyLevel
    }
}

extension LearningRecordModel {
    func toDomain() -> LearningRecord {
        LearningRecord(
            id: id,
            date: date,
            studiedWordCount: studiedWordCount,
            correctCount: correctCount,
            incorrectCount: incorrectCount,
            earnedXP: earnedXP,
            earnedCoins: earnedCoins,
            studyLevel: StudyLevel(rawValue: studyLevel) ?? .beginner
        )
    }
}
