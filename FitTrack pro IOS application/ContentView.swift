//
// ContentView.swift
// FitTrack pro IOS application
//

import SwiftUI

/**
 * Main Content View for FitTrack Pro
 
 * This view serves as the root container for the app, providing:
 * - Authentication state management
 * - Tab-based navigation between main app sections
 * - Consistent styling and theming
 * - Data management for the entire app
 */
struct ContentView: View {
    // MARK: - Environment Objects
    @EnvironmentObject var firebaseManager: FirebaseManager
    
    // MARK: - State Management
    @StateObject private var workoutManager = WorkoutManager()
    @StateObject private var buddyManager = BuddyManager()
    @StateObject private var challengeManager = ChallengeManager()
    @StateObject private var achievementManager = AchievementManager()
    
    
    
    var body: some View {
        Group {
            if firebaseManager.isAuthenticated {
                mainAppView
            } else {
                LoginView(firebaseManager: firebaseManager)
            }
        }
        .onAppear {
            // ✅ Connect WorkoutManager to Firebase
            workoutManager.setFirebaseManager(firebaseManager)
            print("🔗 Connected WorkoutManager to Firebase from ContentView")
        }
    }

    
    private var mainAppView: some View {
        TabView {
            HomeView()
                .environmentObject(workoutManager)
                .environmentObject(achievementManager)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            WorkoutTrackerView()
                .environmentObject(workoutManager)
                .tabItem {
                    Image(systemName: "figure.run")
                    Text("Workouts")
                }
            // MARK: - Home Dashboard Tab
            HomeView()
                .environmentObject(workoutManager)
                .environmentObject(achievementManager)
                .environmentObject(firebaseManager)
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
        .accentColor(Color.purple)
        .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
        .environmentObject(FirebaseManager())
}
