요구사항을 꼼꼼히 읽었어. 개인 프로젝트 수준에 맞게, 과도하지 않으면서도 확장 가능한 설계를 작성할게.방대한 요구사항이지만 개인 프로젝트 스케일에 맞게 실용적으로 설계할게. 총 16개 항목을 체계적으로 정리하겠어.---

# English Level Up — 시스템 설계 문서

## 1. 전체 시스템 아키텍처

위 다이어그램이 전체 레이어 구조야. 4개 레이어로 단순하게 구성했어.

**Presentation** → View만 알고, ViewModel을 observe한다. **ViewModel** → UseCase를 호출하고, View에 상태를 publish한다. **Domain** → 비즈니스 로직만 담고, 저장 구현체를 모른다. **Data** → Repository 구현체가 SwiftData와 JSON을 실제로 다룬다.

서버는 MVP에서 없고, 추후 Repository 구현체 교체만으로 서버 연동 가능하도록 Protocol로 추상화한다.

---

## 2. iOS 앱 구조 제안---

## 3. 핵심 코드 패턴 (MVVM + SwiftData)

```swift
// Domain/Protocols/UserRepositoryProtocol.swift
protocol UserRepositoryProtocol {
    func fetchProfile() async throws -> UserProfile?
    func saveProfile(_ profile: UserProfile) async throws
    func updateXP(_ amount: Int) async throws
    func updateCoins(_ amount: Int) async throws
}

// Data/Repositories/LocalUserRepository.swift
final class LocalUserRepository: UserRepositoryProtocol {
    private let context: ModelContext
    init(context: ModelContext) { self.context = context }

    func fetchProfile() async throws -> UserProfile? {
        let descriptor = FetchDescriptor<UserProfileModel>()
        return try context.fetch(descriptor).first?.toDomain()
    }
    func saveProfile(_ profile: UserProfile) async throws {
        let model = UserProfileModel(from: profile)
        context.insert(model)
        try context.save()
    }
    // ... 나머지 구현
}

// Presentation/Home/HomeViewModel.swift
@Observable
final class HomeViewModel {
    var profile: UserProfile?
    var isLoading = false

    private let userRepo: any UserRepositoryProtocol

    init(userRepo: any UserRepositoryProtocol) {
        self.userRepo = userRepo
    }

    func loadProfile() async {
        isLoading = true
        defer { isLoading = false }
        profile = try? await userRepo.fetchProfile()
    }
}
```

---

## 4. 화면 구성 및 사용자 흐름**AppRouter 패턴** (화면 전환 중앙 관리):

```swift
// App/AppRouter.swift
enum AppRoute {
    case onboarding, levelTest, home
}

@Observable
final class AppRouter {
    var currentRoute: AppRoute = .onboarding

    func decideStartRoute(hasProfile: Bool, hasTestResult: Bool) {
        if !hasProfile { currentRoute = .onboarding }
        else if !hasTestResult { currentRoute = .levelTest }
        else { currentRoute = .home }
    }
}

// EnglishLevelUpApp.swift
@main
struct EnglishLevelUpApp: App {
    @State private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(router)
        }
        .modelContainer(for: [UserProfileModel.self, LearningRecordModel.self, OwnedItemModel.self])
    }
}
```

---

## 5. 레벨 테스트 설계

```swift
// Resources/Content/level_test_questions.json
// 각 문제는 beginner/intermediate/advanced 태그를 가짐
[
  {
    "id": "lt_001",
    "question": "\"apple\"의 뜻은?",
    "options": ["사과", "바나나", "포도", "딸기"],
    "answer": "사과",
    "difficulty": "beginner"   // beginner | intermediate | advanced
  },
  {
    "id": "lt_010",
    "question": "\"exhausted\"의 뜻은?",
    "options": ["기쁜", "매우 피곤한", "배고픈", "졸린"],
    "answer": "매우 피곤한",
    "difficulty": "advanced"
  }
]

// Domain/UseCases/LevelTestUseCase.swift
struct LevelTestUseCase {
    // 총 10문제: beginner 4 + intermediate 3 + advanced 3
    func buildQuestions(from pool: [LevelTestQuestion]) -> [LevelTestQuestion] {
        let b = pool.filter { $0.difficulty == .beginner }.shuffled().prefix(4)
        let m = pool.filter { $0.difficulty == .intermediate }.shuffled().prefix(3)
        let a = pool.filter { $0.difficulty == .advanced }.shuffled().prefix(3)
        return Array(b + m + a)
    }

    // 채점 → 레벨 판정
    // beginner 정답수 ≥ 3이고 intermediate 정답수 ≤ 1 → 초보
    // intermediate 정답수 ≥ 2이고 advanced 정답수 ≤ 1 → 중급
    // advanced 정답수 ≥ 2 → 고급
    func evaluate(answers: [LevelTestAnswer]) -> StudyLevel {
        let bScore = answers.filter { $0.difficulty == .beginner && $0.isCorrect }.count
        let mScore = answers.filter { $0.difficulty == .intermediate && $0.isCorrect }.count
        let aScore = answers.filter { $0.difficulty == .advanced && $0.isCorrect }.count

        if aScore >= 2 { return .advanced }
        if mScore >= 2 { return .intermediate }
        return .beginner
    }
}
```

---

## 6. 단어 학습 데이터 구조

```swift
// Domain/Models/Word.swift
struct Word: Identifiable, Codable {
    let id: String           // "word_001"
    let english: String      // "apple"
    let korean: String       // "사과"
    let level: StudyLevel    // .beginner | .intermediate | .advanced
    let imageName: String?   // "img_apple" (Assets에 없으면 nil)
    let exampleSentence: String? // "I eat an apple." (후순위, nullable)
    let phonetic: String?    // "/ˈæp.əl/" (후순위, nullable)
}

// Resources/Content/words_beginner.json 예시
[
  { "id": "w_b_001", "english": "apple", "korean": "사과", "level": "beginner", "imageName": "img_apple" },
  { "id": "w_b_002", "english": "dog", "korean": "개", "level": "beginner", "imageName": "img_dog" }
]

// 학습 세션: 한 세트 = 레벨에 맞는 단어 10개
// Data/Content/WordContentLoader.swift
final class WordContentLoader {
    func loadWords(for level: StudyLevel) throws -> [Word] {
        let filename = switch level {
            case .beginner: "words_beginner"
            case .intermediate: "words_intermediate"
            case .advanced: "words_advanced"
        }
        guard let url = Bundle.main.url(forResource: filename, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            throw AppError.contentLoadFailed(filename)
        }
        return try JSONDecoder().decode([Word].self, from: data)
    }
}
```

퀴즈 생성 로직:

```swift
// Domain/UseCases/QuizUseCase.swift
struct QuizUseCase {
    // 보기 4개 생성: 정답 1 + 같은 레벨 오답 3
    func buildQuestions(from words: [Word], allWords: [Word]) -> [QuizQuestion] {
        words.map { word in
            let distractors = allWords
                .filter { $0.id != word.id }
                .shuffled()
                .prefix(3)
                .map { $0.korean }
            let options = ([word.korean] + distractors).shuffled()
            return QuizQuestion(word: word, options: options, correctAnswer: word.korean)
        }
    }
}
```

---

## 7. 경험치 / 코인 / 레벨업 시스템

```swift
// Utilities/Constants.swift
enum GameConstants {
    // XP 설정
    static let xpPerCorrectAnswer = 10
    static let xpBonusStreak3 = 5    // 3연속 정답 보너스
    static let xpBonusStreak5 = 10   // 5연속 정답 보너스
    static let xpPerSessionComplete = 20  // 세션 완료 보너스

    // 코인 설정
    static let coinPerSession = 5
    static let coinLevelUp = 50

    // 레벨업 XP 임계값 (게임 내 레벨: 1~20)
    // 공식: threshold(lv) = lv * 100
    static func xpThreshold(for level: Int) -> Int { level * 100 }
}

// Domain/UseCases/RewardUseCase.swift
struct RewardUseCase {
    func calculateSessionReward(
        correctCount: Int,
        totalCount: Int,
        streakHistory: [Bool]  // true=정답, 순서대로
    ) -> SessionReward {
        var xp = correctCount * GameConstants.xpPerCorrectAnswer
        xp += GameConstants.xpPerSessionComplete

        // 연속 정답 보너스 계산
        var currentStreak = 0
        for correct in streakHistory {
            if correct {
                currentStreak += 1
                if currentStreak == 3 { xp += GameConstants.xpBonusStreak3 }
                if currentStreak == 5 { xp += GameConstants.xpBonusStreak5 }
            } else {
                currentStreak = 0
            }
        }

        let coins = GameConstants.coinPerSession + (correctCount == totalCount ? 5 : 0) // 만점 보너스
        return SessionReward(xp: xp, coins: coins)
    }

    func checkLevelUp(currentXP: Int, currentGameLevel: Int) -> (didLevelUp: Bool, newLevel: Int) {
        let threshold = GameConstants.xpThreshold(for: currentGameLevel)
        if currentXP >= threshold {
            return (true, currentGameLevel + 1)
        }
        return (false, currentGameLevel)
    }
}
```

레벨 구조 정리 (두 가지 레벨을 혼동하지 않도록):

| 개념 | 설명 | 저장 |
|---|---|---|
| `studyLevel` | 학습 난이도 (초보/중급/고급) | UserProfile |
| `gameLevel` | 게임 레벨 (1~99, XP 기반) | UserProfile |

---

## 8. 캐릭터 꾸미기 시스템

```swift
// Domain/Models/ShopItem.swift
struct ShopItem: Identifiable, Codable {
    let id: String           // "item_hat_001"
    let name: String         // "마법사 모자"
    let category: ItemCategory
    let price: Int           // 코인 가격
    let imageName: String    // Assets 이름

    enum ItemCategory: String, Codable {
        case hat, outfit, accessory  // MVP: 3 카테고리
        // 후속: background, effect
    }
}

// Domain/Models/UserProfile.swift (꾸미기 관련 필드)
struct CharacterEquipment: Codable {
    var hatId: String?
    var outfitId: String?
    var accessoryId: String?
}

// shop_items.json 예시 (총 15~20개로 시작)
[
  { "id": "item_hat_001", "name": "마법사 모자", "category": "hat", "price": 30, "imageName": "hat_wizard" },
  { "id": "item_hat_002", "name": "왕관", "category": "hat", "price": 80, "imageName": "hat_crown" },
  { "id": "item_outfit_001", "name": "탐험가 조끼", "category": "outfit", "price": 50, "imageName": "outfit_explorer" }
]
```

캐릭터 렌더링은 레이어 합성 방식:

```swift
// Presentation/Closet/CharacterPreviewView.swift
struct CharacterPreviewView: View {
    let equipment: CharacterEquipment

    var body: some View {
        ZStack {
            Image("character_base")          // 기본 캐릭터 항상 표시
            if let outfitId = equipment.outfitId {
                Image(outfitId)
            }
            if let hatId = equipment.hatId {
                Image(hatId)
            }
            if let accId = equipment.accessoryId {
                Image(accId)
            }
        }
        .frame(width: 200, height: 200)
    }
}
```

---

## 9. 로컬 저장 방식

SwiftData를 메인 저장소로, UserDefaults는 설정값에만 사용:

```swift
// Data/Persistence/UserProfileModel.swift
@Model
final class UserProfileModel {
    @Attribute(.unique) var id: UUID
    var nickname: String
    var gameLevel: Int
    var currentXP: Int
    var coins: Int
    var studyLevel: String      // "beginner" | "intermediate" | "advanced"
    var hasCompletedLevelTest: Bool
    var equipmentJSON: String   // CharacterEquipment을 JSON 직렬화
    var ownedItemIDs: [String]  // ["item_hat_001", ...]

    init(...) { ... }
    func toDomain() -> UserProfile { ... }
}

@Model
final class LearningRecordModel {
    var date: Date
    var studiedWordCount: Int
    var correctCount: Int
    var incorrectCount: Int
    var earnedXP: Int
    var earnedCoins: Int
    var studyLevel: String
}

@Model
final class OwnedItemModel {
    @Attribute(.unique) var itemID: String
    var purchasedAt: Date
}
```

UserDefaults 사용 범위:

```swift
// Utilities/AppSettings.swift
struct AppSettings {
    @AppStorage("soundEnabled") static var soundEnabled = true
    @AppStorage("notificationEnabled") static var notificationEnabled = true
    // 민감 정보 없음 → Keychain 불필요 (MVP 단계)
}
```

---

## 10. 추후 서버 확장을 고려한 구조

Repository Protocol이 핵심:

```swift
// Domain/Protocols/UserRepositoryProtocol.swift
protocol UserRepositoryProtocol {
    func fetchProfile() async throws -> UserProfile?
    func saveProfile(_ profile: UserProfile) async throws
}

// MVP: LocalUserRepository (SwiftData)
// v2: RemoteUserRepository (URLSession + REST API)
// 전환 비용 = DI 연결부 1곳만 교체

// App/EnglishLevelUpApp.swift
let userRepo: any UserRepositoryProtocol = ProcessInfo.processInfo.environment["USE_REMOTE"] != nil
    ? RemoteUserRepository(baseURL: Config.apiBaseURL)
    : LocalUserRepository(context: modelContext)
```

Word 콘텐츠 확장:

```swift
// 현재: Bundle JSON → 추후: 원격 JSON 다운로드 후 로컬 캐시
protocol WordRepositoryProtocol {
    func fetchWords(level: StudyLevel) async throws -> [Word]
}

// MVP: LocalWordRepository (Bundle JSON)
// v2: RemoteWordRepository (다운로드 + FileManager 캐시)
```

---

## 11. 에러 처리 방식

```swift
// Utilities/AppError.swift
enum AppError: LocalizedError {
    case contentLoadFailed(String)
    case persistenceFailed(String)
    case profileNotFound
    case insufficientCoins(required: Int, available: Int)

    var errorDescription: String? {
        switch self {
        case .contentLoadFailed(let file): return "학습 데이터를 불러올 수 없어요 (\(file))"
        case .persistenceFailed: return "저장에 실패했어요. 다시 시도해 주세요."
        case .profileNotFound: return "프로필을 찾을 수 없어요."
        case .insufficientCoins(let req, let avail): return "코인이 부족해요. 필요: \(req), 보유: \(avail)"
        }
    }
}

// ViewModel에서 에러 처리
@Observable
final class QuizViewModel {
    var errorMessage: String?
    var showError = false

    func submitAnswer(_ answer: String) async {
        do {
            try await quizUseCase.submit(answer)
        } catch let error as AppError {
            errorMessage = error.errorDescription
            showError = true
        } catch {
            errorMessage = "알 수 없는 오류가 발생했어요."
            showError = true
        }
    }
}

// View에서 에러 표시
.alert("오류", isPresented: $viewModel.showError) {
    Button("확인") {}
} message: {
    Text(viewModel.errorMessage ?? "")
}
```

---

## 12. 테스트 전략

개인 프로젝트이므로 핵심 로직 Unit Test에 집중:

```
EnglishLevelUpTests/
  Domain/
    LevelTestUseCaseTests.swift    // 채점 로직, 레벨 판정
    RewardUseCaseTests.swift       // XP 계산, 레벨업 판정
    QuizUseCaseTests.swift         // 문제 생성, 보기 검증
  Data/
    WordContentLoaderTests.swift   // JSON 파싱 성공/실패

EnglishLevelUpUITests/
  OnboardingUITests.swift          // 닉네임 입력 → 레벨 테스트 진입
  QuizFlowUITests.swift            // 퀴즈 완료 → 결과 화면
```

핵심 테스트 예:

```swift
// LevelTestUseCaseTests.swift
func test_allAdvancedCorrect_returnsAdvancedLevel() {
    let useCase = LevelTestUseCase()
    let answers = makeAnswers(bCorrect: 4, mCorrect: 3, aCorrect: 3)
    XCTAssertEqual(useCase.evaluate(answers: answers), .advanced)
}

func test_onlyBeginnerCorrect_returnsBeginnerLevel() {
    let useCase = LevelTestUseCase()
    let answers = makeAnswers(bCorrect: 4, mCorrect: 0, aCorrect: 0)
    XCTAssertEqual(useCase.evaluate(answers: answers), .beginner)
}

// RewardUseCaseTests.swift
func test_streak5_grantsCorrectBonus() {
    let useCase = RewardUseCase()
    let history = [true, true, true, true, true]
    let reward = useCase.calculateSessionReward(correctCount: 5, totalCount: 5, streakHistory: history)
    // 기본 50 + 세션완료 20 + streak3 5 + streak5 10 = 85
    XCTAssertEqual(reward.xp, 85)
}
```

---

## 13. GitHub 브랜치 전략

개인 프로젝트이므로 심플하게:

```
main          ← 항상 빌드 가능 상태, TestFlight 배포 기준
develop       ← 통합 브랜치
feature/*     ← 기능 개발 (feature/quiz-view, feature/closet-system)
fix/*         ← 버그 수정 (fix/xp-calculation)
release/*     ← 배포 준비 (release/1.0.0)
```

브랜치 규칙:
- `feature/*` → `develop` PR merge
- `develop` → `main` merge 시 TestFlight 배포 트리거
- `main`에 직접 push 금지 (혼자라도 PR 습관 유지)

커밋 메시지 규칙 (Conventional Commits 기반):

```
feat: 퀴즈 결과 화면 구현
fix: XP 계산 시 연속 정답 보너스 누적 오류 수정
refactor: WordContentLoader JSON 파싱 로직 개선
test: RewardUseCase 단위 테스트 추가
chore: SwiftLint 규칙 추가
```

---

## 14. GitHub Actions CI 설계

```yaml
# .github/workflows/ci.yml
name: CI

on:
  push:
    branches: [develop, main]
  pull_request:
    branches: [develop, main]

jobs:
  test:
    runs-on: macos-14
    steps:
      - uses: actions/checkout@v4

      - name: Select Xcode
        run: sudo xcode-select -s /Applications/Xcode_15.4.app

      - name: Cache SPM packages
        uses: actions/cache@v4
        with:
          path: .build
          key: ${{ runner.os }}-spm-${{ hashFiles('**/Package.resolved') }}

      - name: Build & Test
        run: |
          xcodebuild test \
            -scheme EnglishLevelUp \
            -destination 'platform=iOS Simulator,name=iPhone 15,OS=17.4' \
            -resultBundlePath TestResults \
            | xcpretty

      - name: Upload test results
        uses: actions/upload-artifact@v4
        if: failure()
        with:
          name: test-results
          path: TestResults.xcresult
```

---

## 15. TestFlight 배포 흐름

```yaml
# .github/workflows/deploy.yml
name: Deploy to TestFlight

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: macos-14
    steps:
      - uses: actions/checkout@v4

      - name: Install certificates
        env:
          P12_BASE64: ${{ secrets.DISTRIBUTION_CERT_P12 }}
          P12_PASSWORD: ${{ secrets.CERT_PASSWORD }}
          PROVISIONING_PROFILE_BASE64: ${{ secrets.PROVISIONING_PROFILE }}
        run: |
          # 인증서 + 프로비저닝 프로파일 설치
          echo "$P12_BASE64" | base64 --decode > cert.p12
          security import cert.p12 -P "$P12_PASSWORD" -A
          echo "$PROVISIONING_PROFILE_BASE64" | base64 --decode > profile.mobileprovision
          mkdir -p ~/Library/MobileDevice/Provisioning\ Profiles
          cp profile.mobileprovision ~/Library/MobileDevice/Provisioning\ Profiles/

      - name: Bump build number
        run: |
          BUILD_NUMBER=${{ github.run_number }}
          /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD_NUMBER" EnglishLevelUp/Info.plist

      - name: Archive
        run: |
          xcodebuild archive \
            -scheme EnglishLevelUp \
            -archivePath EnglishLevelUp.xcarchive \
            -configuration Release

      - name: Export IPA
        run: |
          xcodebuild -exportArchive \
            -archivePath EnglishLevelUp.xcarchive \
            -exportPath ./export \
            -exportOptionsPlist ExportOptions.plist

      - name: Upload to TestFlight
        env:
          APP_STORE_CONNECT_API_KEY: ${{ secrets.ASC_API_KEY }}
          APP_STORE_CONNECT_ISSUER_ID: ${{ secrets.ASC_ISSUER_ID }}
          APP_STORE_CONNECT_KEY_ID: ${{ secrets.ASC_KEY_ID }}
        run: |
          xcrun altool --upload-app \
            --type ios \
            --file ./export/EnglishLevelUp.ipa \
            --apiKey "$APP_STORE_CONNECT_KEY_ID" \
            --apiIssuer "$APP_STORE_CONNECT_ISSUER_ID"
```

Secrets 설정 목록 (GitHub Repository Settings > Secrets):
- `DISTRIBUTION_CERT_P12` — 배포용 인증서 base64
- `CERT_PASSWORD` — 인증서 비밀번호
- `PROVISIONING_PROFILE` — 프로비저닝 프로파일 base64
- `ASC_API_KEY`, `ASC_ISSUER_ID`, `ASC_KEY_ID` — App Store Connect API

---

## 16. MVP와 확장 버전 경계 구분---

## 설계 핵심 원칙 요약

**Repository Protocol 분리**가 이 설계의 핵심이야. MVP는 LocalRepository로 시작하고, v3에서 RemoteRepository로 교체할 때 ViewModel/UseCase는 전혀 건드리지 않아도 돼. 의존성 주입 지점은 `EnglishLevelUpApp.swift` 한 곳뿐이야.

**두 가지 레벨 개념 구분**도 중요해. `studyLevel`(초보/중급/고급)은 어떤 단어를 보여줄지 결정하고, `gameLevel`(숫자 레벨)은 XP를 쌓아 올라가는 게임 진행도야. 이 둘을 하나로 합치면 나중에 설계가 꼬여.

**Bundle JSON 콘텐츠 구조**는 단어를 레벨별 파일로 분리해 뒀기 때문에, 새 단어 추가는 JSON 파일만 수정하면 돼. v2에서 원격 다운로드로 전환해도 `WordRepositoryProtocol` 구현체만 교체하면 됨.

개발 순서 추천: `SwiftData 모델 세팅 → AppRouter + 온보딩 → 레벨 테스트 → 단어 카드 → 퀴즈 + 보상 → 꾸미기 → CI 연결` 순으로 하면 각 단계마다 빌드 가능한 상태를 유지할 수 있어.