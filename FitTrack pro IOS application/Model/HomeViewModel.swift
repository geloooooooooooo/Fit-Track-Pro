import Foundation
import SwiftUI

@MainActor
class HomeViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var motivationalQuote: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Dependencies
    let workoutManager: WorkoutManager
    let achievementManager: AchievementManager

    // MARK: - Initialization
    init(workoutManager: WorkoutManager, achievementManager: AchievementManager) {
        self.workoutManager = workoutManager
        self.achievementManager = achievementManager
    }

    // MARK: - ZenQuote API fetch
    func fetchZenQuote() async {
        isLoading = true
        errorMessage = nil

        guard let url = URL(string: "https://zenquotes.io/api/random") else {
            motivationalQuote = "Failed to generate quote: Invalid API URL."
            isLoading = false
            return
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let decodedArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
               let first = decodedArray.first,
               let quote = first["q"] as? String,
               let author = first["a"] as? String {
                motivationalQuote = "\"\(quote)\" — \(author)"
            } else {
                motivationalQuote = "No motivational quote available."
            }
        } catch {
            motivationalQuote = "Failed to fetch motivational quote."
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // You can add more functions here for daily progress etc
}
