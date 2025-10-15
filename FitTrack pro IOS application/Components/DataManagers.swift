import Foundation
import SwiftUI
import FirebaseFirestore

// MARK: - Workout Manager
class WorkoutManager: ObservableObject {
    @Published var workouts: [Workout] = []
    @Published var weeklyStats: WeeklyStats = WeeklyStats()
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private var firebaseManager: FirebaseManager?
    
    // MARK: - Initialization
    init(firebaseManager: FirebaseManager? = nil) {
        self.firebaseManager = firebaseManager
        calculateWeeklyStats()
    }
    
    // MARK: - Set Firebase Manager (Called from ContentView)
    func setFirebaseManager(_ manager: FirebaseManager) {
        print("🔗 setFirebaseManager called")
        self.firebaseManager = manager
        print("🔗 FirebaseManager set, loading workouts...")
        loadWorkoutsFromFirebase()
    }
    
    // MARK: - Add Workout (WITH FIREBASE!)
    func addWorkout(_ workout: Workout) {
        // Add to local array immediately
        workouts.append(workout)
        calculateWeeklyStats()
        
        print("📝 Adding workout...")
        // ✅ Save to Firebase if available
        if let firebaseManager = firebaseManager {
            print("✅ Firebase available, saving...")
            firebaseManager.saveWorkout(workout)
            print("✅ Workout saved to Firebase")
        } else {
            print("⚠️ Firebase not available - firebaseManager is nil")
        }
    }
    
    // MARK: - Load from Firebase
    func loadWorkoutsFromFirebase() {
        guard let firebaseManager = firebaseManager else {
            print("⚠️ Cannot load workouts - FirebaseManager is nil")
            return
        }
        
        print("🔄 Fetching workouts from Firebase...")
        isLoading = true
        
        firebaseManager.fetchWorkouts { [weak self] fetchedWorkouts in
            DispatchQueue.main.async {
                self?.workouts = fetchedWorkouts
                self?.calculateWeeklyStats()
                self?.isLoading = false
                print("✅ Loaded \(fetchedWorkouts.count) workouts from Firebase")
            }
        }
    }
    
    // MARK: - Delete Workout
    func deleteWorkout(_ workout: Workout) {
        if let index = workouts.firstIndex(where: { $0.id == workout.id }) {
            workouts.remove(at: index)
            calculateWeeklyStats()
            
            // Delete from Firebase
            if let firebaseManager = firebaseManager {
                firebaseManager.deleteWorkout(workout)
            }
        }
    }
    
    // MARK: - Calculate Weekly Stats
    func calculateWeeklyStats() {
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        let weeklyWorkouts = workouts.filter { workout in
            workout.date >= weekStart
        }
        
        weeklyStats = WeeklyStats(
            totalDuration: weeklyWorkouts.reduce(0) { $0 + $1.duration },
            totalCalories: weeklyWorkouts.reduce(0) { $0 + $1.caloriesBurned },
            workoutCount: weeklyWorkouts.count
        )
    }
    
    // MARK: - Refresh (Pull to refresh)
    func refresh() {
        loadWorkoutsFromFirebase()
    }
}




// MARK: - Buddy Manager

class BuddyManager: ObservableObject {
    @Published var availableBuddies: [Buddy] = []
    @Published var matchedBuddies: [Buddy] = []

    func fetchBuddies(firebaseManager: FirebaseManager, completion: @escaping () -> Void) {
        firebaseManager.fetchBuddiesFromFirestore { buddies in
            self.availableBuddies = buddies
            completion()
        }
    }

    func matchWithBuddy(_ buddy: Buddy) {
        if let index = availableBuddies.firstIndex(where: { $0.id == buddy.id }) {
            let matchedBuddy = availableBuddies[index].isMatched(true)
            matchedBuddies.append(matchedBuddy)
            availableBuddies.remove(at: index)
        }
    }

    func loadSampleBuddies() {
        availableBuddies = [
            Buddy(name: "Jane Doe", location: "Melbourne"),
            Buddy(name: "Mike Johnson", location: "Sydney"),
            Buddy(name: "Sarah Wilson", location: "Brisbane"),
            Buddy(name: "Allan Joe", location: "Melbourne"),
            Buddy(name: "Mark Jimson", location: "Sydney"),
            Buddy(name: "Shan William", location: "Brisbane"),
            Buddy(name: "Alice Dohet", location: "Melbourne"),
            Buddy(name: "Micky Johnson", location: "Sydney"),
            Buddy(name: "Sarah Willy", location: "Brisbane"),
            Buddy(name: "Jane Drew", location: "Melbourne"),
            Buddy(name: "Mike John", location: "Sydney"),
            Buddy(name: "Sarah Wilmont", location: "Brisbane")
        ]

    }
}




// MARK: - Challenge Manager
class ChallengeManager: ObservableObject {
    @Published var activeChallenges: [Challenge] = []
    @Published var completedChallenges: [Challenge] = []
    
    init() {
        loadSampleChallenges()
    }
    
    func joinChallenge(_ challenge: Challenge) {
        // Implementation for joining challenges
    }
    
    private func loadSampleChallenges() {
        activeChallenges = [
            Challenge(title: "30-Day Calf Raises", description: "Complete 30 calf raises daily", target: 30, currentProgress: 15, unit: "reps", startDate: Date(), endDate: Date().addingTimeInterval(2592000), participants: 45, isActive: true),
            Challenge(title: "Weekly Running", description: "Run 20km this week", target: 20, currentProgress: 12, unit: "km", startDate: Date(), endDate: Date().addingTimeInterval(604800), participants: 23, isActive: true)
        ]
    }
}

// MARK: - Achievement Manager
class AchievementManager: ObservableObject {
    @Published var achievements: [Achievement] = []
    
    init() {
        loadSampleAchievements()
    }
    
    func unlockAchievement(_ achievement: Achievement) {
        if let index = achievements.firstIndex(where: { $0.id == achievement.id }) {
            achievements[index].isUnlocked = true
            achievements[index].dateUnlocked = Date()
        }
    }
    
    private func loadSampleAchievements() {
        achievements = [
            Achievement(title: "First Workout", description: "Complete your first workout", icon: "star.fill", isUnlocked: true, progress: 1, target: 1, dateUnlocked: Date().addingTimeInterval(-86400)),
            Achievement(title: "Week Warrior", description: "Complete 5 workouts in a week", icon: "trophy.fill", isUnlocked: false, progress: 3, target: 5),
            Achievement(title: "Calorie Burner", description: "Burn 1000 calories in a week", icon: "flame.fill", isUnlocked: false, progress: 750, target: 1000),
            Achievement(title: "Social Butterfly", description: "Connect with 3 workout buddies", icon: "person.2.fill", isUnlocked: false, progress: 1, target: 3)
        ]
    }
}
