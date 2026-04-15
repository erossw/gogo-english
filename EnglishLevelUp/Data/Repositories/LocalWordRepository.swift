import Foundation

final class LocalWordRepository: WordRepositoryProtocol {
    func fetchWords(level: StudyLevel) async throws -> [Word] {
        let fileName: String
        switch level {
        case .beginner:
            fileName = "words_beginner"
        case .intermediate:
            fileName = "words_intermediate"
        case .advanced:
            fileName = "words_advanced"
        }

        let data: Data
        if let url = Bundle.main.url(forResource: fileName, withExtension: "json") {
            data = try Data(contentsOf: url)
        } else if let url = Bundle.main.url(forResource: fileName, withExtension: "json", subdirectory: "Resources/Content") {
            data = try Data(contentsOf: url)
        } else {
            throw AppError.contentLoadFailed(fileName)
        }

        return try JSONDecoder().decode([Word].self, from: data)
    }
}
