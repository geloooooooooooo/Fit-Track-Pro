//
//  FirebaseManager.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//  Modified by Serg
//

import Foundation
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import SwiftData

/**
 * Firebase Manager
 *  
 * Handles all cloud data operations using Firebase Firestore.
 * Provides real-time synchronization and backup capabilities.
 */
class FirebaseManager: ObservableObject {
    private let db = Firestore.firestore()
    private var authStateListener: AuthStateDidChangeListenerHandle?
    
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    /// Initialize Authentication Listener
    ///
    /// Force logs out on app launch (only during for development)
    /// Added error handling for testing
 
    init() {
        setupAuthListener()
        
        do {
            try Auth.auth().signOut()
            print("Forced sign-out on app launch")
        } catch {
            print("Error forcing sign-out: \(error)")
        }
    }
    
    
    
    deinit {
        if let listener = authStateListener {
            Auth.auth().removeStateDidChangeListener(listener)
        }
    }
    
    //MARK: - Cache data to SwiftData
    func cacheWorkoutsLocally(_ workouts: [Workout], modelContext: ModelContext) {
        for workout in workouts {
            let cachedWorkout = SwiftDataWorkout.fromWorkout(workout)
            modelContext.insert(cachedWorkout)
        }
        
        do {
            try modelContext.save()
            print("Workouts saved to local cache.")
        } catch {
            print("Failed to save to cache: \(error)")
        }
    }
    
    // MARK: - Authentication
    
    /// Authentication
    private func setupAuthListener() {
        authStateListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                self?.isAuthenticated = user != nil
                self?.currentUser = user
            }
        }
    }
    
    /// Anonymous Logging
    func signInAnonymously() {
        Auth.auth().signInAnonymously { [weak self] result, error in
            if let error = error {
                print("Anonymous sign-in failed: \(error)")
            } else {
                print("Anonymous sign-in successful")
            }
        }
    }
    
    // MARK: - User Account Management
    
    /// <#Description#>
    /// - Parameters:
    ///   - email: <#email description#>
    ///   - password: <#password description#>
    ///   - completion: <#completion description#>
    func createUser(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("User creation failed: \(error)")
                    completion(false, error.localizedDescription)
                } else {
                    print("User created successfully: \(result?.user.uid ?? "unknown")")
                    completion(true, nil)
                    self?.fetchCurrentUserProfile()
                }
            }
        }
    }
    
    /// <#Description#>
    /// - Parameters:
    ///   - email: <#email description#>
    ///   - password: <#password description#>
    ///   - completion: <#completion description#>
    func signIn(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Sign-in failed: \(error)")
                    completion(false, error.localizedDescription)
                } else {
                    print("Sign-in successful: \(result?.user.uid ?? "unknown")")
                    completion(true, nil)
                    self?.fetchCurrentUserProfile()
                }
            }
        }
    }
    
    func signOut() {
        do {
            try Auth.auth().signOut()
            print("Sign-out successful")
        } catch {
            print("Sign-out failed: \(error)")
        }
    }
    
    func resetPassword(email: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Password reset failed: \(error)")
                    completion(false, error.localizedDescription)
                } else {
                    print("Password reset email sent")
                    completion(true, nil)
                }
            }
        }
    }
    
    
    // MARK: - User-Scoped Workout Methods (Updated)
    
    func saveWorkout(_ workout: Workout) {
        guard let userId = currentUser?.uid else {
            print("❌ No authenticated user")
            return
        }
        
        let workoutData: [String: Any] = [
            "type": workout.type.rawValue,
            "duration": workout.duration,
            "caloriesBurned": workout.caloriesBurned,
            "date": Timestamp(date: workout.date),
            "notes": workout.notes,
            "exercises": workout.exercises.map { exercise in
                [
                    "name": exercise.name,
                    "sets": exercise.sets,
                    "reps": exercise.reps,
                    "weight": exercise.weight ?? 0,
                    "duration": exercise.duration ?? 0
                ]
            }
        ]
        
        db.collection("users")
            .document(userId)
            .collection("workouts")
            .document(workout.id.uuidString)
            .setData(workoutData) { error in
                if let error = error {
                    print("❌ Error saving workout: \(error)")
                } else {
                    print("✅ Workout saved to users/\(userId)/workouts")
                }
            }
    }

    func fetchWorkouts(completion: @escaping ([Workout]) -> Void) {
        guard let userId = currentUser?.uid else {
            print("❌ No authenticated user")
            completion([])
            return
        }
        
        db.collection("users")
            .document(userId)
            .collection("workouts")
            .order(by: "date", descending: true)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("❌ Error fetching workouts: \(error)")
                    completion([])
                    return
                }
                
                let workouts = snapshot?.documents.compactMap { doc -> Workout? in
                    let data = doc.data()
                    
                    guard let typeString = data["type"] as? String,
                          let type = Workout.WorkoutType(rawValue: typeString),
                          let duration = data["duration"] as? TimeInterval,
                          let caloriesBurned = data["caloriesBurned"] as? Int,
                          let timestamp = data["date"] as? Timestamp,
                          let notes = data["notes"] as? String else {
                        return nil
                    }
                    
                    let date = timestamp.dateValue()
                    let exercisesData = data["exercises"] as? [[String: Any]] ?? []
                    
                    let exercises: [Exercise] = exercisesData.compactMap { exerciseData in
                        guard let name = exerciseData["name"] as? String,
                              let sets = exerciseData["sets"] as? Int,
                              let reps = exerciseData["reps"] as? Int else {
                            return nil
                        }
                        
                        let weight = exerciseData["weight"] as? Double
                        let duration = exerciseData["duration"] as? TimeInterval
                        
                        return Exercise(
                            name: name,
                            sets: sets,
                            reps: reps,
                            weight: weight != 0 ? weight : nil,
                            duration: duration != 0 ? duration : nil
                        )
                    }
                    
                    return Workout(
                        type: type,
                        duration: duration,
                        caloriesBurned: caloriesBurned,
                        date: date,
                        notes: notes,
                        exercises: exercises
                    )
                } ?? []
                
                print("✅ Fetched \(workouts.count) workouts from Firebase")
                completion(workouts)
            }
    }
    
    // MARK: - Delete Workout
    func deleteWorkout(_ workout: Workout) {
        guard let userId = currentUser?.uid else {
            print("❌ No authenticated user")
            return
        }
        
        db.collection("users")
            .document(userId)
            .collection("workouts")
            .document(workout.id.uuidString)
            .delete { error in
                if let error = error {
                    print("❌ Error deleting workout: \(error)")
                } else {
                    print("✅ Workout deleted from Firebase")
                }
            }
    }




    // MARK: - Make parseWorkout public
    func parseWorkout(from document: QueryDocumentSnapshot) -> Workout? {
        let data = document.data()
        
        guard let typeString = data["type"] as? String,
              let type = Workout.WorkoutType(rawValue: typeString),
              let duration = data["duration"] as? TimeInterval,
              let caloriesBurned = data["caloriesBurned"] as? Int,
              let timestamp = data["date"] as? Timestamp,
              let notes = data["notes"] as? String else {
            print("⚠️ Failed to parse workout from document")
            return nil
        }
        
        let date = timestamp.dateValue()
        let exercisesData = data["exercises"] as? [[String: Any]] ?? []
        let exercises = exercisesData.compactMap { parseExercise(from: $0) }
        
        // Create workout with parsed ID from document
        var workout = Workout(
            type: type,
            duration: duration,
            caloriesBurned: caloriesBurned,
            date: date,
            notes: notes,
            exercises: exercises
        )
        
        // Override the ID with Firebase document ID
        if let uuid = UUID(uuidString: document.documentID) {
            workout = Workout(
                type: type,
                duration: duration,
                caloriesBurned: caloriesBurned,
                date: date,
                notes: notes,
                exercises: exercises
            )
        }
        
        return workout
    }

    

    // MARK: - User Profile Operations
    func saveUserProfile(_ profile: 	UserProfile) {
        guard let userId = currentUser?.uid else {
            print("❌ No authenticated user")
            return
        }
        
        let profileData: [String: Any] = [
            "userId": userId,
            "name": profile.name,
            "email": profile.email,
            "location": profile.location,
            "bio": profile.bio,
            "fitnessGoals": profile.fitnessGoals,
            "createdDate": Timestamp(date: profile.createdDate),
            "lastUpdated": Timestamp(date: Date())
        ]
        
        db.collection("users")
            .document(userId)
            .collection("profile")
            .document("info")
            .setData(profileData, merge: true) { error in
                if let error = error {
                    print("❌ Error saving profile: \(error)")
                } else {
                    print("✅ Profile saved successfully")
                }
            }
    }

    func fetchUserProfile(completion: @escaping (UserProfile?) -> Void) {
        guard let userId = currentUser?.uid else {
            completion(nil)
            return
        }
        
        db.collection("users")
            .document(userId)
            .collection("profile")
            .document("info")
            .getDocument { document, error in
                if let error = error {
                    print("❌ Error fetching profile: \(error)")
                    completion(nil)
                    return
                }
                
                guard let document = document, document.exists,
                      let data = document.data() else {
                    completion(nil)
                    return
                }
                
                let profile = UserProfile(
                    userId: data["userId"] as? String ?? userId,
                    name: data["name"] as? String ?? "",
                    email: data["email"] as? String ?? "",
                    location: data["location"] as? String ?? "",
                    bio: data["bio"] as? String ?? "",
                    fitnessGoals: data["fitnessGoals"] as? [String] ?? [],
                    createdDate: (data["createdDate"] as? Timestamp)?.dateValue() ?? Date(),
                    lastUpdated: (data["lastUpdated"] as? Timestamp)?.dateValue() ?? Date()
                )
                
                completion(profile)
            }
    }
    
    @Published var currentUserProfile: UserProfile? = nil

    func fetchCurrentUserProfile() {
        guard let userId = currentUser?.uid else {
            currentUserProfile = nil
            return
        }
        db.collection("users").document(userId)
            .collection("profile")
            .document("info")
            .getDocument { document, error in
                if let error = error {
                    print("Failed to fetch user profile: \(error)")
                    self.currentUserProfile = nil
                    return
                }
                guard let document = document, document.exists,
                      let data = document.data() else {
                    self.currentUserProfile = nil
                    return
                }
                
                let profile = UserProfile(
                    id: UUID(uuidString: document.documentID) ?? UUID(),
                    userId: data["userId"] as? String ?? "",
                    name: data["name"] as? String ?? "",
                    email: data["email"] as? String ?? "",
                    location: data["location"] as? String ?? "",
                    bio: data["bio"] as? String ?? "",
                    profileImageURL: data["profileImageURL"] as? String,
                    fitnessGoals: data["fitnessGoals"] as? [String] ?? [],
                    createdDate: (data["createdDate"] as? Timestamp)?.dateValue() ?? Date(),
                    lastUpdated: (data["lastUpdated"] as? Timestamp)?.dateValue() ?? Date()
                )
                DispatchQueue.main.async {
                    self.currentUserProfile = profile
                }
            }
    }


    // MARK: - Achievement Operations
    
    func saveAchievement(_ achievement: Achievement) {
        guard isAuthenticated else { return }
        
        let achievementData: [String: Any] = [
            "title": achievement.title,
            "description": achievement.description,
            "icon": achievement.icon,
            "isUnlocked": achievement.isUnlocked,
            "progress": achievement.progress,
            "target": achievement.target,
            "dateUnlocked": achievement.dateUnlocked ?? Date(),
            "lastUpdated": Date()
        ]
        
        db.collection("achievements").document(achievement.title).setData(achievementData) { error in
            if let error = error {
                print("Error saving achievement to Firebase: \(error)")
            } else {
                print("Achievement saved to Firebase successfully")
            }
        }
    }
    
    func fetchAchievements(completion: @escaping ([Achievement]) -> Void) {
        guard isAuthenticated else { 
            completion([])
            return 
        }
        
        db.collection("achievements")
            .order(by: "dateUnlocked", descending: true)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error fetching achievements from Firebase: \(error)")
                    completion([])
                    return
                }
                
                var achievements: [Achievement] = []
                for document in snapshot?.documents ?? [] {
                    if let achievement = self.parseAchievement(from: document) {
                        achievements.append(achievement)
                    }
                }
                completion(achievements)
            }
    }
    
    // MARK: - Buddy Operations
    
    /// Save a buddy's profile to Firestore buddies collection
    func saveBuddy(_ buddy: Buddy) {
        guard isAuthenticated else { return }

        let buddyData: [String: Any] = [
            "userId": buddy.id.uuidString, // Use userId for uniqueness and filtering
            "name": buddy.name,
            "profileImage": buddy.profileImage,
            "distance": buddy.distance,
            "focus": buddy.focus,
            "bio": buddy.bio,
            "isMatched": buddy.isMatched,
            "lastUpdated": Date()
        ]

        // Save under 'users' collection or 'buddies' collection as per your structure
        db.collection("users").document(buddy.id.uuidString).setData(buddyData) { error in
            if let error = error {
                print("Error saving buddy to Firebase: \(error)")
            } else {
                print("Buddy saved to Firebase successfully")
            }
        }
    }

    // Fetch buddies from Firestore excluding current user by userId
    func fetchBuddies(completion: @escaping ([Buddy]) -> Void) {
        guard let currentUserId = currentUser?.uid else {
            completion([])
            return
        }

        db.collection("users")
            .whereField("userId", isNotEqualTo: currentUserId)
            .order(by: "distance", descending: false)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error fetching buddies from Firebase: \(error)")
                    completion([])
                    return
                }

                var buddies: [Buddy] = []
                for document in snapshot?.documents ?? [] {
                    if let buddy = self.parseBuddy(from: document) {
                        buddies.append(buddy)
                    }
                }
                completion(buddies)
            }
    }

    // Helper function to parse Buddy from Firestore document
    func parseBuddy(from document: DocumentSnapshot) -> Buddy? {
        let data = document.data() ?? [:]

        guard let name = data["name"] as? String,
              let profileImage = data["profileImage"] as? String,
              let distance = data["distance"] as? Double,
              let focus = data["focus"] as? [String],
              let bio = data["bio"] as? String else {
            return nil
        }

        return Buddy(
            id: UUID(uuidString: document.documentID) ?? UUID(),
            name: name,
            profileImage: profileImage,
            distance: distance,
            focus: focus,
            bio: bio,
            isMatched: data["isMatched"] as? Bool ?? false,
            matchedDate: nil // add if you want to fetch
        )
    }

    
    // MARK: - Challenge Operations
    
    func saveChallenge(_ challenge: Challenge) {
        guard isAuthenticated else { return }
        
        let challengeData: [String: Any] = [
            "id": challenge.id.uuidString,
            "title": challenge.title,
            "description": challenge.description,
            "target": challenge.target,
            "currentProgress": challenge.currentProgress,
            "unit": challenge.unit,
            "startDate": challenge.startDate,
            "endDate": challenge.endDate,
            "participants": challenge.participants,
            "isActive": challenge.isActive,
            "lastUpdated": Date()
        ]
        
        db.collection("challenges").document(challenge.id.uuidString).setData(challengeData) { error in
            if let error = error {
                print("Error saving challenge to Firebase: \(error)")
            } else {
                print("Challenge saved to Firebase successfully")
            }
        }
    }
    
    func fetchChallenges(completion: @escaping ([Challenge]) -> Void) {
        guard isAuthenticated else { 
            completion([])
            return 
        }
        
        db.collection("challenges")
            .order(by: "startDate", descending: true)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error fetching challenges from Firebase: \(error)")
                    completion([])
                    return
                }
                
                var challenges: [Challenge] = []
                for document in snapshot?.documents ?? [] {
                    if let challenge = self.parseChallenge(from: document) {
                        challenges.append(challenge)
                    }
                }
                completion(challenges)
            }
    }
    
    // MARK: - Data Synchronization
    
    func syncAllData() {
        // This method will be called by UnifiedDataManager
        // to ensure all cloud data is synchronized
        print("Syncing all data to Firebase...")
    }
    
    // MARK: - Private Parsing Methods

            
    private func parseExercise(from data: [String: Any]) -> Exercise? {
        guard let name = data["name"] as? String,
              let sets = data["sets"] as? Int,
              let reps = data["reps"] as? Int else {
            return nil
        }
        
        let weight = data["weight"] as? Double
        let duration = data["duration"] as? TimeInterval
        
        return Exercise(
            name: name,
            sets: sets,
            reps: reps,
            weight: weight,
            duration: duration
        )
    }
    
    /// <#Description#>
    /// - Parameter document: <#document description#>
    /// - Returns: <#description#>
    private func parseUserProfile(from document: DocumentSnapshot) -> UserProfile? {
        guard let data = document.data() else { return nil }
        
        guard let name = data["name"] as? String,
              let email = data["email"] as? String,
              let fitnessGoals = data["fitnessGoals"] as? [String],
              let currentWeight = data["currentWeight"] as? Double,
              let height = data["height"] as? Double,
              let age = data["age"] as? Int
        else {
            return nil
        }
        
        let targetWeight = data["targetWeight"] as? Double
        
        return UserProfile(
            id: UUID(uuidString: document.documentID) ?? UUID(),
            userId: data["userId"] as? String ?? "",
            name: data["name"] as? String ?? "",
            email: data["email"] as? String ?? "",
            location: data["location"] as? String ?? "",
            bio: data["bio"] as? String ?? "",
            profileImageURL: data["profileImageURL"] as? String,
            fitnessGoals: data["fitnessGoals"] as? [String] ?? [],
            createdDate: (data["createdDate"] as? Timestamp)?.dateValue() ?? Date(),
            lastUpdated: (data["lastUpdated"] as? Timestamp)?.dateValue() ?? Date()
        )

    }
    
    private func parseAchievement(from document: QueryDocumentSnapshot) -> Achievement? {
        let data = document.data()
        
        guard let title = data["title"] as? String,
              let description = data["description"] as? String,
              let icon = data["icon"] as? String,
              let isUnlocked = data["isUnlocked"] as? Bool,
              let progress = data["progress"] as? Int,
              let target = data["target"] as? Int else {
            return nil
        }
        
        let dateUnlocked = data["dateUnlocked"] as? Date
        
        return Achievement(
            title: title,
            description: description,
            icon: icon,
            isUnlocked: isUnlocked,
            progress: progress,
            target: target,
            dateUnlocked: dateUnlocked
        )
    }
    
    private func parseBuddy(from document: QueryDocumentSnapshot) -> Buddy? {
        let data = document.data()
        
        guard let idString = data["id"] as? String,
              let id = UUID(uuidString: idString),
              let name = data["name"] as? String,
              let profileImage = data["profileImage"] as? String,
              let distance = data["distance"] as? Double,
              let focus = data["focus"] as? [String],
              let bio = data["bio"] as? String,
              let isMatched = data["isMatched"] as? Bool else {
            return nil
        }
        
        return Buddy(
            name: name,
            profileImage: profileImage,
            distance: distance,
            focus: focus,
            bio: bio,
            isMatched: isMatched
        )
    }
    
    private func parseChallenge(from document: QueryDocumentSnapshot) -> Challenge? {
        let data = document.data()
        
        guard let idString = data["id"] as? String,
              let id = UUID(uuidString: idString),
              let title = data["title"] as? String,
              let description = data["description"] as? String,
              let target = data["target"] as? Int,
              let currentProgress = data["currentProgress"] as? Int,
              let unit = data["unit"] as? String,
              let startDate = data["startDate"] as? Date,
              let endDate = data["endDate"] as? Date,
              let participants = data["participants"] as? Int,
              let isActive = data["isActive"] as? Bool else {
            return nil
        }
        
        return Challenge(
            title: title,
            description: description,
            target: target,
            currentProgress: currentProgress,
            unit: unit,
            startDate: startDate,
            endDate: endDate,
            participants: participants,
            isActive: isActive
        )
    }
    
    
    

    
    
    
    
}
