import Foundation

struct WordStudyUseCase {
    func buildSessionWords(from words: [Word], count: Int = 10) -> [Word] {
        Array(words.shuffled().prefix(count))
    }
}
