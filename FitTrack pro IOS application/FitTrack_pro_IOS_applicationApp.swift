//
// FitTrack_pro_IOS_applicationApp.swift
// FitTrack pro IOS application
//

import SwiftUI
import Firebase

@main
struct FitTrack_pro_IOSApp: App {
    // MARK: - State Objects
    @StateObject private var firebaseManager = FirebaseManager()
    @StateObject private var workoutManager = WorkoutManager()
    @StateObject private var achievementManager = AchievementManager()
    @StateObject private var buddyManager = BuddyManager()
    @StateObject private var challengeManager = ChallengeManager()
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(firebaseManager)
                .environmentObject(workoutManager)
                .environmentObject(achievementManager)
                .environmentObject(buddyManager)
                .environmentObject(challengeManager)
                .modelContainer(for: [
                    SwiftDataWorkout.self,
                    SwiftDataExercise.self,
                    SwiftDataUserProfile.self
                ])
                
        }
    }
}
