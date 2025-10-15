//
//  DataModels.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//  Modified by Serg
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
struct Buddy: Identifiable {
    let id: UUID
    let name: String
    let location: String
    let bio: String
    let profileImage: String?
    let isMatched: Bool
    let matchedDate: Date?
    
 
    init(
        id: UUID = UUID(),
        name: String,
        location: String,
        bio: String,
        profileImage: String? = nil,
        isMatched: Bool = false,
        matchedDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.location = location
        self.bio = bio
        self.profileImage = profileImage
        self.isMatched = isMatched
        self.matchedDate = matchedDate
    }

    func withMatched(_ matched: Bool) -> Buddy {
        Buddy(
            id: id,
            name: name,
            location: location,
            bio: bio,
            profileImage: profileImage,
            isMatched: matched,
            matchedDate: matched ? Date() : matchedDate
        )
    }
}


// MARK: - Buddy Request
struct BuddyRequest: Identifiable, Codable {
    let id: UUID
    var fromUserId: String
    var toUserId: String
    var status: RequestStatus
    var createdDate: Date
    
    enum RequestStatus: String, Codable {
        case pending
        case accepted
        case rejected
    }
    
    init(id: UUID = UUID(), fromUserId: String, toUserId: String, status: RequestStatus = .pending, createdDate: Date = Date()) {
        self.id = id
        self.fromUserId = fromUserId
        self.toUserId = toUserId
        self.status = status
        self.createdDate = createdDate
    }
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
struct UserProfile: Identifiable, Codable {
    let id: UUID
    var userId: String        // Firebase Auth User ID
    var name: String
    var email: String
    var location: String
    var bio: String
    var profileImageURL: String?
    var fitnessGoals: [String]
    var createdDate: Date
    var lastUpdated: Date

    init(
        id: UUID = UUID(),
        userId: String = "",
        name: String = "",
        email: String = "",
        location: String = "",
        bio: String = "",
        profileImageURL: String? = nil,
        fitnessGoals: [String] = [],
        createdDate: Date = Date(),
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.email = email
        self.location = location
        self.bio = bio
        self.profileImageURL = profileImageURL
        self.fitnessGoals = fitnessGoals
        self.createdDate = createdDate
        self.lastUpdated = lastUpdated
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

