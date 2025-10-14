//
//  UnifiedDataManager.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//
/*
import Foundation
import SwiftUI
import Combine

/**
 * Unified Data Manager
 *
 * Coordinates data flow between SwiftData (local) and Firebase (cloud).
 * Provides a single interface for all data operations with automatic synchronization.
 */
@MainActor
class UnifiedDataManager: ObservableObject {
    // MARK: - Published Properties
    @Published var workouts: [Workout] = []
    @Published var userProfile: UserProfile?
    @Published var achievements: [Achievement] = []
    @Published var buddies: [Buddy] = []
    @Published var challenges: [Challenge] = []
    @Published var weeklyStats: WeeklyStats = WeeklyStats()
    
    // MARK: - Data Managers
    private let swiftDataManager = SwiftDataManager()
    let firebaseManager = FirebaseManager()
    
    // MARK: - Synchronization State
    @Published var isSyncing = false
    @Published var lastSyncDate: Date?
    @Published var isOnline = false
    
    // MARK: - Initialization
    init() {
        setupInitialData()
        // Don't auto sign-in - let user choose to create account or sign in
        // setupFirebaseAuth()
    }
    
    // MARK: - Setup Methods
    
    private func setupInitialData() {
        // Load data from local storage first
        loadLocalData()
        
        // Then attempt to sync with Firebase
        syncWithFirebase()
    }
    
    private func setupFirebaseAuth() {
        // Sign in anonymously to Firebase
        print("🔥 Setting up Firebase authentication...")
        firebaseManager.signInAnonymously()
    }
    
    private func loadLocalData() {
        workouts = swiftDataManager.fetchWorkouts()
        userProfile = swiftDataManager.fetchUserProfile()
        achievements = swiftDataManager.fetchAchievements()
        buddies = swiftDataManager.fetchBuddies()
        challenges = swiftDataManager.fetchChallenges()
        calculateWeeklyStats()
    }
    
    private func syncWithFirebase() {
        guard !isSyncing else { return }
        
        print("🔄 Starting Firebase sync...")
        isSyncing = true
        
        // Sync workouts
        firebaseManager.fetchWorkouts { [weak self] firebaseWorkouts in
            guard let self = self else { return }
            
            print("📥 Fetched \(firebaseWorkouts.count) workouts from Firebase")
            
            // Merge local and Firebase data
            self.mergeWorkouts(local: self.workouts, remote: firebaseWorkouts)
            
            // Sync other data types
            self.syncUserProfile()
        }
    }
    
    private func mergeWorkouts(local: [Workout], remote: [Workout]) {
        // Simple merge strategy: prefer remote data if it's newer
        var mergedWorkouts = local
        
        for remoteWorkout in remote {
            if let localIndex = mergedWorkouts.firstIndex(where: { $0.id == remoteWorkout.id }) {
                // Update existing workout
                mergedWorkouts[localIndex] = remoteWorkout
            } else {
                // Add new workout
                mergedWorkouts.append(remoteWorkout)
            }
        }
        
        workouts = mergedWorkouts.sorted { $0.date > $1.date }
        calculateWeeklyStats()
    }
    
    private func syncUserProfile() {
        firebaseManager.fetchUserProfile { [weak self] firebaseProfile in
            guard let self = self else { return }
            
            if let firebaseProfile = firebaseProfile {
                self.userProfile = firebaseProfile
            }
            
            self.syncAchievements()
        }
    }
    
    private func syncAchievements() {
        firebaseManager.fetchAchievements { [weak self] firebaseAchievements in
            guard let self = self else { return }
            
            self.achievements = firebaseAchievements
            self.syncBuddies()
        }
    }
    
    private func syncBuddies() {
        firebaseManager.fetchBuddies { [weak self] firebaseBuddies in
            guard let self = self else { return }
            
            self.buddies = firebaseBuddies
            self.syncChallenges()
        }
    }
    
    private func syncChallenges() {
        firebaseManager.fetchChallenges { [weak self] firebaseChallenges in
            guard let self = self else { return }
            
            self.challenges = firebaseChallenges
            self.finishSync()
        }
    }
    
    private func finishSync() {
        isSyncing = false
        lastSyncDate = Date()
        isOnline = true
    }
    
    // MARK: - Workout Operations
    
    func addWorkout(_ workout: Workout) {
        // Add to local storage
        swiftDataManager.saveWorkout(workout)
        workouts.append(workout)
        calculateWeeklyStats()
        
        // Sync to Firebase
        print("💾 Saving workout to Firebase: \(workout.type)")
        firebaseManager.saveWorkout(workout)
    }
    
    func updateWorkout(_ workout: Workout) {
        // Update local storage
        swiftDataManager.updateWorkout(workout)
        if let index = workouts.firstIndex(where: { $0.id == workout.id }) {
            workouts[index] = workout
        }
        calculateWeeklyStats()
        
        // Sync to Firebase
        firebaseManager.saveWorkout(workout)
    }
    
    func deleteWorkout(_ workout: Workout) {
        // Delete from local storage
        swiftDataManager.deleteWorkout(workout)
        workouts.removeAll { $0.id == workout.id }
        calculateWeeklyStats()
        
        // Delete from Firebase
        firebaseManager.deleteWorkout(workout)
    }
    
    // MARK: - User Profile Operations
    
    func saveUserProfile(_ profile: UserProfile) {
        // Save to local storage
        swiftDataManager.saveUserProfile(profile)
        userProfile = profile
        
        // Sync to Firebase
        firebaseManager.saveUserProfile(profile)
    }
    
    // MARK: - Achievement Operations
    
    func addAchievement(_ achievement: Achievement) {
        // Add to local storage
        swiftDataManager.saveAchievement(achievement)
        achievements.append(achievement)
        
        // Sync to Firebase
        firebaseManager.saveAchievement(achievement)
    }
    
    func updateAchievement(_ achievement: Achievement) {
        // Update local storage
        swiftDataManager.updateAchievement(achievement)
        if let index = achievements.firstIndex(where: { $0.title == achievement.title }) {
            achievements[index] = achievement
        }
        
        // Sync to Firebase
        firebaseManager.saveAchievement(achievement)
    }
    
    // MARK: - Buddy Operations
    
    func addBuddy(_ buddy: Buddy) {
        // Add to local storage
        swiftDataManager.saveBuddy(buddy)
        buddies.append(buddy)
        
        // Sync to Firebase
        firebaseManager.saveBuddy(buddy)
    }
    
    func updateBuddy(_ buddy: Buddy) {
        // Update local storage
        swiftDataManager.updateBuddy(buddy)
        if let index = buddies.firstIndex(where: { $0.id == buddy.id }) {
            buddies[index] = buddy
        }
        
        // Sync to Firebase
        firebaseManager.saveBuddy(buddy)
    }
    
    // MARK: - Challenge Operations
    
    func addChallenge(_ challenge: Challenge) {
        // Add to local storage
        swiftDataManager.saveChallenge(challenge)
        challenges.append(challenge)
        
        // Sync to Firebase
        firebaseManager.saveChallenge(challenge)
    }
    
    func updateChallenge(_ challenge: Challenge) {
        // Update local storage
        swiftDataManager.updateChallenge(challenge)
        if let index = challenges.firstIndex(where: { $0.id == challenge.id }) {
            challenges[index] = challenge
        }
        
        // Sync to Firebase
        firebaseManager.saveChallenge(challenge)
    }
    
    // MARK: - Data Management Methods
    
    func manualSync() {
        syncWithFirebase()
    }
    
    func forceSyncFromFirebase() {
        isSyncing = true
        
        firebaseManager.fetchWorkouts { [weak self] firebaseWorkouts in
            guard let self = self else { return }
            
            // Replace local data with Firebase data
            self.workouts = firebaseWorkouts.sorted { $0.date > $1.date }
            self.calculateWeeklyStats()
            
            // Save to local storage
            for workout in firebaseWorkouts {
                self.swiftDataManager.saveWorkout(workout)
            }
            
            self.syncUserProfile()
        }
    }
    
    func clearAllData() {
        swiftDataManager.clearAllData()
        workouts.removeAll()
        userProfile = nil
        achievements.removeAll()
        buddies.removeAll()
        challenges.removeAll()
        weeklyStats = WeeklyStats()
        
        // Note: We don't clear Firebase data as it might be shared
        print("Local data cleared. Firebase data preserved.")
    }
    
    // MARK: - Statistics Calculation
    
    private func calculateWeeklyStats() {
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
    
    func exportData() -> Data? {
        let exportData: [String: Any] = [
            "workouts": workouts,
            "userProfile": userProfile as Any,
            "achievements": achievements,
            "buddies": buddies,
            "challenges": challenges,
            "lastSyncDate": lastSyncDate as Any
        ]
        
        return try? JSONSerialization.data(withJSONObject: exportData, options: [])
    }
}
*/
