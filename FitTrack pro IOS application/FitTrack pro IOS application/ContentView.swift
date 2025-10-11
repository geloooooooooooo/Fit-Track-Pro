import SwiftUI

/**
 * Main Content View for FitTrack Pro
 *
 * This view serves as the root container for the app, providing:
 * - Tab-based navigation between main app sections
 * - Consistent styling and theming
 * - Data management for the entire app
 */
struct ContentView: View {
    // MARK: - State Management
    @StateObject private var workoutManager = WorkoutManager()
    @StateObject private var buddyManager = BuddyManager()
    @StateObject private var challengeManager = ChallengeManager()
    @StateObject private var achievementManager = AchievementManager()
    
    var body: some View {
        TabView {
            // MARK: - Home Dashboard Tab
            HomeView()
                .environmentObject(workoutManager)
                .environmentObject(achievementManager)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            // MARK: - Workout Tracker Tab
            WorkoutTrackerView()
                .environmentObject(workoutManager)
                .tabItem {
                    Image(systemName: "figure.run")
                    Text("Workouts")
                }
            
            // MARK: - Buddy Match Tab
            BuddyMatchView()
                .environmentObject(buddyManager)
                .tabItem {
                    Image(systemName: "person.2.fill")
                    Text("Buddies")
                }
            
            // MARK: - Community Challenges Tab
            CommunityChallengeView()
                .environmentObject(challengeManager)
                .tabItem {
                    Image(systemName: "trophy.fill")
                    Text("Challenges")
                }
            
            // MARK: - Achievements Tab
            AchievementsView()
                .environmentObject(achievementManager)
                .tabItem {
                    Image(systemName: "star.fill")
                    Text("Achievements")
                }
        }
        .accentColor(Color("AccentColor"))
        .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
}

