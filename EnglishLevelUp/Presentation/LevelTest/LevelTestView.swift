import SwiftUI

struct LevelTestView: View {
    @State private var viewModel: LevelTestViewModel
    private let onCompleted: () -> Void

    init(viewModel: LevelTestViewModel, onCompleted: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onCompleted = onCompleted
    }

    var body: some View {
        VStack(spacing: 16) {
            if viewModel.isLoading {
                ProgressView("Loading Questions...")
            } else if let question = viewModel.currentQuestion {
                Text("Question \(viewModel.currentIndex + 1) / \(viewModel.questions.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(question.question)
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 8)

                ForEach(question.options, id: \.self) { option in
                    Button {
                        viewModel.selectedOption = option
                    } label: {
                        HStack {
                            Text(option)
                            Spacer()
                            if viewModel.selectedOption == option {
                                Image(systemName: "checkmark.circle.fill")
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.selectedOption != nil)
                }

                if let feedback = viewModel.feedbackMessage {
                    Text(feedback)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle((viewModel.isCurrentSelectionCorrect ?? false) ? .green : .orange)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button(viewModel.isLastQuestion ? "Finish Test" : "Next") {
                    Task {
                        let didFinish = await viewModel.submitAnswer()
                        if didFinish {
                            onCompleted()
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.selectedOption == nil)
                .padding(.top, 8)
            } else {
                Text("문제를 불러오지 못했어요.")
                    .foregroundStyle(.secondary)
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .padding(24)
        .navigationTitle("Level Test")
        .task {
            await viewModel.loadQuestionsIfNeeded()
        }
    }
}
