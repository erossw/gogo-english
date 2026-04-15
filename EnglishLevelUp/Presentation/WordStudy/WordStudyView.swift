import SwiftUI

struct WordStudyView: View {
    @State private var viewModel: WordStudyViewModel
    private let onCompleted: () -> Void

    init(viewModel: WordStudyViewModel, onCompleted: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onCompleted = onCompleted
    }

    var body: some View {
        VStack(spacing: 16) {
            if viewModel.isLoading {
                ProgressView("Loading words...")
            } else if let word = viewModel.currentWord {
                Text("Word Study \(viewModel.progressText)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(word.english)
                    .font(.largeTitle.weight(.bold))
                    .padding(.top, 12)

                if viewModel.showMeaning {
                    Text(word.korean)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.blue)
                } else {
                    Text("뜻을 맞춰보세요")
                        .foregroundStyle(.secondary)
                }

                if !viewModel.showMeaning {
                    Button("정답 보기") {
                        viewModel.revealMeaning()
                    }
                    .buttonStyle(.bordered)
                } else if viewModel.currentIndex < viewModel.words.count - 1 {
                    Button("다음 단어") {
                        viewModel.nextWord()
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button("학습 완료") {
                        Task {
                            if await viewModel.completeSession() {
                                onCompleted()
                            }
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                Text("학습 단어가 없어요.")
                    .foregroundStyle(.secondary)
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .padding(24)
        .navigationTitle("Word Study")
        .task {
            await viewModel.loadSessionIfNeeded()
        }
    }
}
