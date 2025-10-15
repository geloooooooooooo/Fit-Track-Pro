//
//  SwiftDataModels.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//

import Foundation
import SwiftData
import SwiftUI

// MARK: - SwiftData Models for Local Persistence

@Model
class SwiftDataWorkout {
    var id: UUID
    var type: String
    var duration: TimeInterval
    var caloriesBurned: Int
    var date: Date
    var notes: String
    var exercises: [SwiftDataExercise]
    
    init(type: String, duration: TimeInterval, caloriesBurned: Int, date: Date, notes: String, exercises: [SwiftDataExercise] = []) {
        self.id = UUID()
        self.type = type
        self.duration = duration
        self.caloriesBurned = caloriesBurned
        self.date = date
        self.notes = notes
        self.exercises = exercises
    }
    
    // Convert to regular Workout model
    func toWorkout() -> Workout {
        return Workout(
            type: Workout.WorkoutType(rawValue: type) ?? .custom,
            duration: duration,
            caloriesBurned: caloriesBurned,
            date: date,
            notes: notes,
            exercises: exercises.map { $0.toExercise() }
        )
    }
    
    // Create from regular Workout model
    static func fromWorkout(_ workout: Workout) -> SwiftDataWorkout {
        return SwiftDataWorkout(
            type: workout.type.rawValue,
            duration: workout.duration,
            caloriesBurned: workout.caloriesBurned,
            date: workout.date,
            notes: workout.notes,
            exercises: workout.exercises.map { SwiftDataExercise.fromExercise($0) }
        )
    }
}

@Model
class SwiftDataExercise {
    var id: UUID
    var name: String
    var sets: Int
    var reps: Int
    var weight: Double?
    var duration: TimeInterval?
    
    init(name: String, sets: Int, reps: Int, weight: Double? = nil, duration: TimeInterval? = nil) {
        self.id = UUID()
        self.name = name
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.duration = duration
    }
    
    // Convert to regular Exercise model
    func toExercise() -> Exercise {
        return Exercise(
            name: name,
            sets: sets,
            reps: reps,
            weight: weight,
            duration: duration
        )
    }
    
    // Create from regular Exercise model
    static func fromExercise(_ exercise: Exercise) -> SwiftDataExercise {
        return SwiftDataExercise(
            name: exercise.name,
            sets: exercise.sets,
            reps: exercise.reps,
            weight: exercise.weight,
            duration: exercise.duration
        )
    }
}

@Model
class SwiftDataUserProfile {
    var id: UUID
    var name: String
    var email: String
    var fitnessGoals: [String]
    var currentWeight: Double
    var targetWeight: Double?
    var height: Double
    var age: Int
    var activityLevel: String
    var lastUpdated: Date
    
    init(name: String, email: String, fitnessGoals: [String], currentWeight: Double, targetWeight: Double? = nil, height: Double, age: Int, activityLevel: String) {
        self.id = UUID()
        self.name = name
        self.email = email
        self.fitnessGoals = fitnessGoals
        self.currentWeight = currentWeight
        self.targetWeight = targetWeight
        self.height = height
        self.age = age
        self.activityLevel = activityLevel
        self.lastUpdated = Date()
    }
    
    // Convert to regular UserProfile model
    func toUserProfile() -> UserProfile {
        return UserProfile(
            name: name,
            email: email,
            fitnessGoals: fitnessGoals,
            currentWeight: currentWeight,
            targetWeight: targetWeight,
            height: height,
            age: age,
            activityLevel: UserProfile.ActivityLevel(rawValue: activityLevel) ?? .moderatelyActive
        )
    }
    
    // Create from regular UserProfile model
    static func fromUserProfile(_ profile: UserProfile) -> SwiftDataUserProfile {
        return SwiftDataUserProfile(
            name: profile.name,
            email: profile.email,
            fitnessGoals: profile.fitnessGoals,
            currentWeight: profile.currentWeight,
            targetWeight: profile.targetWeight,
            height: profile.height,
            age: profile.age,
            activityLevel: profile.activityLevel.rawValue
        )
    }
}

@Model
class SwiftDataAchievement {
    var id: UUID
    var title: String
    var achievementDescription: String
    var icon: String
    var isUnlocked: Bool
    var progress: Int
    var target: Int
    var dateUnlocked: Date?
    var lastUpdated: Date
    
    init(title: String, description: String, icon: String, isUnlocked: Bool, progress: Int, target: Int, dateUnlocked: Date? = nil) {
        self.id = UUID()
        self.title = title
        self.achievementDescription = description
        self.icon = icon
        self.isUnlocked = isUnlocked
        self.progress = progress
        self.target = target
        self.dateUnlocked = dateUnlocked
        self.lastUpdated = Date()
    }
    
    // Convert to regular Achievement model
    func toAchievement() -> Achievement {
        return Achievement(
            title: title,
            description: achievementDescription,
            icon: icon,
            isUnlocked: isUnlocked,
            progress: progress,
            target: target,
            dateUnlocked: dateUnlocked
        )
    }
    
    // Create from regular Achievement model
    static func fromAchievement(_ achievement: Achievement) -> SwiftDataAchievement {
        return SwiftDataAchievement(
            title: achievement.title,
            description: achievement.description,
            icon: achievement.icon,
            isUnlocked: achievement.isUnlocked,
            progress: achievement.progress,
            target: achievement.target,
            dateUnlocked: achievement.dateUnlocked
        )
    }
}

@Model
class SwiftDataBuddy {
    var id: UUID
    var name: String
    var profileImage: String
    var distance: Double
    var focus: [String]
    var bio: String
    var isMatched: Bool
    var lastUpdated: Date
    
    init(name: String, profileImage: String, distance: Double, focus: [String], bio: String, isMatched: Bool = false) {
        self.id = UUID()
        self.name = name
        self.profileImage = profileImage
        self.distance = distance
        self.focus = focus
        self.bio = bio
        self.isMatched = isMatched
        self.lastUpdated = Date()
    }
    
    // Convert to regular Buddy model
    func toBuddy() -> Buddy {
        return Buddy(
            name: name,
            profileImage: profileImage,
            distance: distance,
            focus: focus,
            bio: bio,
            isMatched: isMatched
        )
    }
    
    // Create from regular Buddy model
    static func fromBuddy(_ buddy: Buddy) -> SwiftDataBuddy {
        return SwiftDataBuddy(
            name: buddy.name,
            profileImage: buddy.profileImage,
            distance: buddy.distance,
            focus: buddy.focus,
            bio: buddy.bio,
            isMatched: buddy.isMatched
        )
    }
}

@Model
class SwiftDataChallenge {
    var id: UUID
    var title: String
    var challengeDescription: String
    var target: Int
    var currentProgress: Int
    var unit: String
    var startDate: Date
    var endDate: Date
    var participants: Int
    var isActive: Bool
    var lastUpdated: Date
    
    init(title: String, description: String, target: Int, currentProgress: Int, unit: String, startDate: Date, endDate: Date, participants: Int, isActive: Bool) {
        self.id = UUID()
        self.title = title
        self.challengeDescription = description
        self.target = target
        self.currentProgress = currentProgress
        self.unit = unit
        self.startDate = startDate
        self.endDate = endDate
        self.participants = participants
        self.isActive = isActive
        self.lastUpdated = Date()
    }
    
    // Convert to regular Challenge model
    func toChallenge() -> Challenge {
        return Challenge(
            title: title,
            description: challengeDescription,
            target: target,
            currentProgress: currentProgress,
            unit: unit,
            startDate: startDate,
            endDate: endDate,
            participants: participants,
            isActive: isActive
        )
    }
    
    // Create from regular Challenge model
    static func fromChallenge(_ challenge: Challenge) -> SwiftDataChallenge {
        return SwiftDataChallenge(
            title: challenge.title,
            description: challenge.description,
            target: challenge.target,
            currentProgress: challenge.currentProgress,
            unit: challenge.unit,
            startDate: challenge.startDate,
            endDate: challenge.endDate,
            participants: challenge.participants,
            isActive: challenge.isActive
        )
    }
}