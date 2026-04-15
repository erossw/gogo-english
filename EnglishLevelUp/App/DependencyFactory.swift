import SwiftData

enum DependencyFactory {
    static func userRepository(context: ModelContext) -> any UserRepositoryProtocol {
        LocalUserRepository(context: context)
    }

    static func levelTestRepository() -> any LevelTestRepositoryProtocol {
        LocalLevelTestRepository()
    }

    static func learningRecordRepository(context: ModelContext) -> any LearningRecordRepositoryProtocol {
        LocalLearningRecordRepository(context: context)
    }

    static func wordRepository() -> any WordRepositoryProtocol {
        LocalWordRepository()
    }
}
