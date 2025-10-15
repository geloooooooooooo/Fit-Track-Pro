//
//  SwiftDataManager.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
// Modified by Serg
//

import Foundation
import SwiftData
import SwiftUI

/**
 * SwiftData Manager
 *
 * Handles all local data persistence operations using SwiftData.
 * Provides CRUD operations for all app data models.
 */
@MainActor
class SwiftDataManager: ObservableObject {
    private var modelContainer: ModelContainer
    private var modelContext: ModelContext
    
    init() {
        do {
            // Create model container with all SwiftData models
            modelContainer = try ModelContainer(for: 
                SwiftDataWorkout.self,
                SwiftDataExercise.self,
                SwiftDataUserProfile.self,
                SwiftDataAchievement.self,
                SwiftDataBuddy.self,
                SwiftDataChallenge.self
            )
            // Note: ModelContainer.mainContext doesn't exist in SwiftData
            // We'll need to get the model context from the environment
            // For now, we'll handle this in the app initialization
            modelContext = modelContainer.mainContext
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
    
    // MARK: - Workout Operations
    
    func saveWorkout(_ workout: Workout) {
        let swiftDataWorkout = SwiftDataWorkout.fromWorkout(workout)
        modelContext.insert(swiftDataWorkout)
        saveContext()
    }
    
    func fetchWorkouts() -> [Workout] {
        let descriptor = FetchDescriptor<SwiftDataWorkout>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        
        do {
            let swiftDataWorkouts = try modelContext.fetch(descriptor)
            return swiftDataWorkouts.map { $0.toWorkout() }
        } catch {
            print("Error fetching workouts: \(error)")
            return []
        }
    }
    
    func updateWorkout(_ workout: Workout) {
        let descriptor = FetchDescriptor<SwiftDataWorkout>(
            predicate: #Predicate { $0.id == workout.id }
        )
        
        do {
            let results = try modelContext.fetch(descriptor)
            if let existingWorkout = results.first {
                existingWorkout.type = workout.type.rawValue
                existingWorkout.duration = workout.duration
                existingWorkout.caloriesBurned = workout.caloriesBurned
                existingWorkout.date = workout.date
                existingWorkout.notes = workout.notes
                existingWorkout.exercises = workout.exercises.map { SwiftDataExercise.fromExercise($0) }
                saveContext()
            }
        } catch {
            print("Error updating workout: \(error)")
        }
    }
    
    func deleteWorkout(_ workout: Workout) {
        let descriptor = FetchDescriptor<SwiftDataWorkout>(
            predicate: #Predicate { $0.id == workout.id }
        )
        
        do {
            let results = try modelContext.fetch(descriptor)
            if let workoutToDelete = results.first {
                modelContext.delete(workoutToDelete)
                saveContext()
            }
        } catch {
            print("Error deleting workout: \(error)")
        }
    }
    
    // MARK: - User Profile Operations
    
    func saveUserProfile(_ profile: UserProfile) {
        // Delete existing profile first
        deleteUserProfile()
        
        let swiftDataProfile = SwiftDataUserProfile.fromUserProfile(profile)
        modelContext.insert(swiftDataProfile)
        saveContext()
    }
    
    func fetchUserProfile() -> UserProfile? {
        let descriptor = FetchDescriptor<SwiftDataUserProfile>()
        
        do {
            let profiles = try modelContext.fetch(descriptor)
            return profiles.first?.toUserProfile()
        } catch {
            print("Error fetching user profile: \(error)")
            return nil
        }
    }
    
    func deleteUserProfile() {
        let descriptor = FetchDescriptor<SwiftDataUserProfile>()
        
        do {
            let profiles = try modelContext.fetch(descriptor)
            for profile in profiles {
                modelContext.delete(profile)
            }
            saveContext()
        } catch {
            print("Error deleting user profile: \(error)")
        }
    }
    
    // MARK: - Achievement Operations
    
    func saveAchievement(_ achievement: Achievement) {
        let swiftDataAchievement = SwiftDataAchievement.fromAchievement(achievement)
        modelContext.insert(swiftDataAchievement)
        saveContext()
    }
    
    func fetchAchievements() -> [Achievement] {
        let descriptor = FetchDescriptor<SwiftDataAchievement>(
            sortBy: [SortDescriptor(\.dateUnlocked, order: .reverse)]
        )
        
        do {
            let swiftDataAchievements = try modelContext.fetch(descriptor)
            return swiftDataAchievements.map { $0.toAchievement() }
        } catch {
            print("Error fetching achievements: \(error)")
            return []
        }
    }
    
    func updateAchievement(_ achievement: Achievement) {
        let descriptor = FetchDescriptor<SwiftDataAchievement>(
            predicate: #Predicate { $0.title == achievement.title }
        )
        
        do {
            let results = try modelContext.fetch(descriptor)
            if let existingAchievement = results.first {
                existingAchievement.isUnlocked = achievement.isUnlocked
                existingAchievement.progress = achievement.progress
                existingAchievement.dateUnlocked = achievement.dateUnlocked
                existingAchievement.lastUpdated = Date()
                saveContext()
            }
        } catch {
            print("Error updating achievement: \(error)")
        }
    }
    
    // MARK: - Buddy Operations
    
    func saveBuddy(_ buddy: Buddy) {
        let swiftDataBuddy = SwiftDataBuddy.fromBuddy(buddy)
        modelContext.insert(swiftDataBuddy)
        saveContext()
    }
    
    func fetchBuddies() -> [Buddy] {
        let descriptor = FetchDescriptor<SwiftDataBuddy>(
            sortBy: [SortDescriptor(\.location, order: .forward)]
        )

        do {
            let swiftDataBuddies = try modelContext.fetch(descriptor)
            return swiftDataBuddies.map { $0.toBuddy() }
        } catch {
            print("Error fetching buddies: \(error)")
            return []
        }
    }

    
    func updateBuddy(_ buddy: Buddy) {
        let buddyName = buddy.name
        let descriptor = FetchDescriptor<SwiftDataBuddy>(
            predicate: #Predicate { $0.name == buddyName }
        )

        
        do {
            let results = try modelContext.fetch(descriptor)
            if let existingBuddy = results.first {
                existingBuddy.isMatched = buddy.isMatched
                existingBuddy.lastUpdated = Date()
                saveContext()
            }
        } catch {
            print("Error updating buddy: \(error)")
        }
    }
    
    // MARK: - Challenge Operations
    
    func saveChallenge(_ challenge: Challenge) {
        let swiftDataChallenge = SwiftDataChallenge.fromChallenge(challenge)
        modelContext.insert(swiftDataChallenge)
        saveContext()
    }
    
    func fetchChallenges() -> [Challenge] {
        let descriptor = FetchDescriptor<SwiftDataChallenge>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        
        do {
            let swiftDataChallenges = try modelContext.fetch(descriptor)
            return swiftDataChallenges.map { $0.toChallenge() }
        } catch {
            print("Error fetching challenges: \(error)")
            return []
        }
    }
    
    func updateChallenge(_ challenge: Challenge) {
        let descriptor = FetchDescriptor<SwiftDataChallenge>(
            predicate: #Predicate { $0.title == challenge.title }
        )
        
        do {
            let results = try modelContext.fetch(descriptor)
            if let existingChallenge = results.first {
                existingChallenge.currentProgress = challenge.currentProgress
                existingChallenge.participants = challenge.participants
                existingChallenge.isActive = challenge.isActive
                existingChallenge.lastUpdated = Date()
                saveContext()
            }
        } catch {
            print("Error updating challenge: \(error)")
        }
    }
    
    // MARK: - Data Synchronization
    
    func syncAllData() {
        // This method will be called by UnifiedDataManager
        // to ensure all local data is up to date
        saveContext()
    }
    
    func clearAllData() {
        // Clear all data (useful for testing or reset)
        do {
            try modelContext.delete(model: SwiftDataWorkout.self)
            try modelContext.delete(model: SwiftDataExercise.self)
            try modelContext.delete(model: SwiftDataUserProfile.self)
            try modelContext.delete(model: SwiftDataAchievement.self)
            try modelContext.delete(model: SwiftDataBuddy.self)
            try modelContext.delete(model: SwiftDataChallenge.self)
            saveContext()
        } catch {
            print("Error clearing all data: \(error)")
        }
    }
    
    // MARK: - Private Methods
    
    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
}
