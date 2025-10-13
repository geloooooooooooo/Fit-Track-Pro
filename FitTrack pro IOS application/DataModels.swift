//
//  DataModels.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//

import Foundation
import SwiftUI

// MARK: - Workout Data Models
struct Workout: Identifiable, Codable {
    let id = UUID()
    var type: WorkoutType
    var duration: TimeInterval
    var caloriesBurned: Int
    var date: Date
    var notes: String
    var exercises: [Exercise]
    
    enum WorkoutType: String, CaseIterable, Codable {
        case cardio = "Cardio"
        case strength = "Strength"
        case core = "Core"
        case yoga = "Yoga"
        case custom = "Custom"
        
        var icon: String {
            switch self {
            case .cardio: return "heart.fill"
            case .strength: return "plus.plus.plus"
            case .core: return "figure.core.training"
            case .yoga: return "figure.mind.and.body"
            case .custom: return "figure.mixed.cardio"
            }
        }
        
        var color: Color {
            switch self {
            case .cardio: return .red
            case .strength: return .blue
            case .core: return .green
            case .yoga: return .purple
            case .custom: return .orange
            }
        }
    }
}

struct Exercise: Identifiable, Codable {
    let id = UUID()
    var name: String
    var sets: Int
    var reps: Int
    var weight: Double?
    var duration: TimeInterval?
}

// MARK: - Buddy Data Models
struct Buddy: Identifiable, Codable {
    let id = UUID()
    var name: String
    var profileImage: String // System image name
    var distance: Double // in km
    var focus: [String]
    var bio: String
    var isMatched: Bool = false
}

// MARK: - Challenge Data Models
struct Challenge: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var target: Int
    var currentProgress: Int
    var unit: String
    var startDate: Date
    var endDate: Date
    var participants: Int
    var isActive: Bool
}

// MARK: - Achievement Data Models
struct Achievement: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var icon: String
    var isUnlocked: Bool
    var progress: Int
    var target: Int
    var dateUnlocked: Date?
}

// MARK: - User Profile
struct UserProfile: Codable {
    var name: String
    var email: String
    var fitnessGoals: [String]
    var currentWeight: Double
    var targetWeight: Double?
    var height: Double
    var age: Int
    var activityLevel: ActivityLevel
    
    enum ActivityLevel: String, CaseIterable, Codable {
        case sedentary = "Sedentary"
        case lightlyActive = "Lightly Active"
        case moderatelyActive = "Moderately Active"
        case veryActive = "Very Active"
        case extremelyActive = "Extremely Active"
    }
}
// MARK: - Weekly Stats
struct WeeklyStats {
    var totalDuration: TimeInterval = 0
    var totalCalories: Int = 0
    var workoutCount: Int = 0
    
    var formattedDuration: String {
        let hours = Int(totalDuration) / 3600
        let minutes = Int(totalDuration) % 3600 / 60
        return "\(hours)h \(minutes)m"
    }
    
    var averageCaloriesPerWorkout: Int {
        workoutCount > 0 ? totalCalories / workoutCount : 0
    }
}


