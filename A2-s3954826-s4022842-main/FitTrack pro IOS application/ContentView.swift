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
    @StateObject private var dataManager = UnifiedDataManager()
    @StateObject private var workoutManager = WorkoutManager()
    @StateObject private var buddyManager = BuddyManager()
    @StateObject private var challengeManager = ChallengeManager()
    @StateObject private var achievementManager = AchievementManager()
    
    var body: some View {
        TabView {
            // MARK: - Home Dashboard Tab
            HomeView()
                .environmentObject(dataManager)
                .environmentObject(workoutManager)
                .environmentObject(achievementManager)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            // MARK: - Workout Tracker Tab
            WorkoutTrackerView()
                .environmentObject(dataManager)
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
            
            // MARK: - AI Recommendations Tab (Moment to Shine Feature)
            WorkoutRecommendationsView()
                .environmentObject(dataManager)
                .tabItem {
                    Image(systemName: "brain.head.profile")
                    Text("AI Coach")
                }
            
            // MARK: - Profile & Settings Tab
            ProfileSettingsView()
                .environmentObject(dataManager)
                .tabItem {
                    Image(systemName: "person.circle.fill")
                    Text("Profile")
                }
        }
        .accentColor(.blue)
        .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
}
