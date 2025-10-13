import SwiftUI
import Firebase

@main
struct FitTrack_pro_IOSApp: App {
    // Create FirebaseManager first
    @StateObject private var firebaseManager = FirebaseManager()
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(firebaseManager)
                .environmentObject(WorkoutManager(firebaseManager: firebaseManager)) 
                .environmentObject(AchievementManager())
                .environmentObject(BuddyManager())
                .environmentObject(ChallengeManager())
        }
    }
}
