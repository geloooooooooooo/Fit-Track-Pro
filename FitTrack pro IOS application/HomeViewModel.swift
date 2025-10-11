//
//  HomeViewModel.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//

import Foundation
import SwiftUI

/**
 * Home ViewModel
 *
 * Manages the state and business logic for the HomeView.
 * Handles user profile data, daily progress, and motivational content.
 */
@MainActor
class HomeViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var userProfile: UserProfile
    @Published var dailyProgress: DailyProgress
    @Published var motivationalQuote: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Dependencies
    private let workoutManager: WorkoutManager
    private let achievementManager: AchievementManager
    
    // MARK: - Initialization
    init(workoutManager: WorkoutManager, achievementManager: AchievementManager) {
        self.workoutManager = workoutManager
        self.achievementManager = achievementManager
        
        // Initialize with sample user profile
        self.userProfile = UserProfile(
            name: "Tam",
            email: "tam@example.com",
            fitnessGoals: ["Weight Loss", "Strength Building"],
            currentWeight: 75.0,
            targetWeight: 70.0,
            height: 175.0,
            age: 25,
            activityLevel: .moderatelyActive
        )
        
        self.dailyProgress = DailyProgress()
        
        loadMotivationalQuote()
        updateDailyProgress()
    }
    
    // MARK: - Public Methods
    func refreshData() {
        isLoading = true
        updateDailyProgress()
        loadMotivationalQuote()
        isLoading = false
    }
    
    func updateUserProfile(_ profile: UserProfile) {
        userProfile = profile
    }
    
    // MARK: - Private Methods
    private func updateDailyProgress() {
        let today = Calendar.current.startOfDay(for: Date())
        let todayWorkouts = workoutManager.workouts.filter { workout in
            Calendar.current.isDate(workout.date, inSameDayAs: today)
        }
        
        dailyProgress = DailyProgress(
            workoutsCompleted: todayWorkouts.count,
            caloriesBurned: todayWorkouts.reduce(0) { $0 + $1.caloriesBurned },
            duration: todayWorkouts.reduce(0) { $0 + $1.duration },
            goalCalories: 500, // Daily goal
            goalWorkouts: 1 // Daily goal
        )
    }
    
    private func loadMotivationalQuote() {
        // Simulate API call for motivational quotes
        let quotes = [
            "The only bad workout is the one that didn't happen.",
            "Your body can do it. It's your mind you have to convince.",
            "Fitness is not about being better than someone else. It's about being better than you used to be.",
            "The groundwork for all happiness is good health.",
            "Take care of your body. It's the only place you have to live."
        ]
        
        motivationalQuote = quotes.randomElement() ?? quotes[0]
    }
}

// MARK: - Supporting Data Structures
struct DailyProgress {
    var workoutsCompleted: Int = 0
    var caloriesBurned: Int = 0
    var duration: TimeInterval = 0
    var goalCalories: Int = 500
    var goalWorkouts: Int = 1
    
    var caloriesProgress: Double {
        guard goalCalories > 0 else { return 0 }
        return min(Double(caloriesBurned) / Double(goalCalories), 1.0)
    }
    
    var workoutsProgress: Double {
        guard goalWorkouts > 0 else { return 0 }
        return min(Double(workoutsCompleted) / Double(goalWorkouts), 1.0)
    }
    
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
