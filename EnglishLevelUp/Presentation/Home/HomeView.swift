import SwiftUI

struct HomeView: View {
    @State private var viewModel: HomeViewModel

    init(viewModel: HomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                }

                if let profile = viewModel.profile {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Hello, \(profile.nickname)")
                            .font(.title2.weight(.bold))
                        Text("Study Level: \(profile.studyLevel.rawValue.capitalized)")
                        Text("Game Level: \(profile.gameLevel)")
                        Text("XP: \(profile.currentXP) / Coins: \(profile.coins)")
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.thinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Text("Recent Learning")
                    .font(.headline)

                ForEach(viewModel.records) { record in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(record.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("Words: \(record.studiedWordCount), Correct: \(record.correctCount)")
                        Text("+\(record.earnedXP) XP, +\(record.earnedCoins) Coins")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
            .padding(20)
        }
        .navigationTitle("Home")
        .task {
            await viewModel.load()
        }
    }
}
