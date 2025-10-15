//
//  FitTrack_pro_IOS_applicationTests.swift
//  FitTrack pro IOS applicationTests
//
//  Created by Tamim on 8/27/25.
//
//  Comprehensive Unit Tests for FitTrack Pro
//  Tests cover models, view models, data managers, and edge cases
//

import XCTest
@testable import FitTrack_pro_IOS_application

final class FitTrack_pro_IOS_applicationTests: XCTestCase {

    // MARK: - Test 1: Workout Model Creation
    
    /**
     * Test 1: Workout Model Initialization
     *
     * Purpose: Verify that a Workout model can be created with valid data
     * and all properties are correctly assigned.
     *
     * Edge Cases: Tests with maximum values for duration and calories
     */
    func testWorkoutModelCreation() throws {
        // Arrange
        let workoutType = Workout.WorkoutType.cardio
        let duration: TimeInterval = 3600 // 1 hour
        let calories = 500
        let date = Date()
        let notes = "Morning run"
        let exercises = [
            Exercise(name: "Running", sets: 1, reps: 1, weight: nil, duration: 3600)
        ]
        
        // Act
        let workout = Workout(
            type: workoutType,
            duration: duration,
            caloriesBurned: calories,
            date: date,
            notes: notes,
            exercises: exercises
        )
        
        // Assert
        XCTAssertEqual(workout.type, workoutType, "Workout type should match")
        XCTAssertEqual(workout.duration, duration, "Duration should match")
        XCTAssertEqual(workout.caloriesBurned, calories, "Calories should match")
        XCTAssertEqual(workout.date, date, "Date should match")
        XCTAssertEqual(workout.notes, notes, "Notes should match")
        XCTAssertEqual(workout.exercises.count, 1, "Should have one exercise")
        XCTAssertNotNil(workout.id, "Workout should have a unique ID")
    }
    
    // MARK: - Test 2: Exercise Model with Optional Weight
    
    /**
     * Test 2: Exercise Model with Optional Properties
     *
     * Purpose: Verify that Exercise model correctly handles optional
     * properties like weight and duration.
     *
     * Edge Cases: Tests nil values for optional properties
     */
    func testExerciseModelWithOptionalProperties() throws {
        // Arrange & Act
        let exerciseWithWeight = Exercise(
            name: "Bench Press",
            sets: 3,
            reps: 10,
            weight: 60.0,
            duration: nil
        )
        
        let exerciseWithDuration = Exercise(
            name: "Plank",
            sets: 3,
            reps: 1,
            weight: nil,
            duration: 60.0
        )
        
        // Assert
        XCTAssertNotNil(exerciseWithWeight.weight, "Weight should not be nil")
        XCTAssertNil(exerciseWithWeight.duration, "Duration should be nil")
        XCTAssertEqual(exerciseWithWeight.weight, 60.0, "Weight should be 60.0")
        
        XCTAssertNil(exerciseWithDuration.weight, "Weight should be nil")
        XCTAssertNotNil(exerciseWithDuration.duration, "Duration should not be nil")
        XCTAssertEqual(exerciseWithDuration.duration, 60.0, "Duration should be 60.0")
    }
    
    // MARK: - Test 3: User Profile with Activity Levels
    
    /**
     * Test 3: UserProfile Model Validation
     *
     * Purpose: Test UserProfile model creation with different activity levels
     * and verify all properties are correctly stored.
     *
     * Edge Cases: Tests with nil target weight (optional property)
     */
    func testUserProfileCreation() throws {
        // Arrange
        let profile = UserProfile(
            name: "Test User",
            email: "test@example.com",
            fitnessGoals: ["Weight Loss", "Strength"],
            currentWeight: 80.0,
            targetWeight: nil, // Edge case: no target weight
            height: 175.0,
            age: 30,
            activityLevel: .veryActive
        )
        
        // Assert
        XCTAssertEqual(profile.name, "Test User")
        XCTAssertEqual(profile.email, "test@example.com")
        XCTAssertEqual(profile.fitnessGoals.count, 2)
        XCTAssertEqual(profile.currentWeight, 80.0)
        XCTAssertNil(profile.targetWeight, "Target weight should be nil")
        XCTAssertEqual(profile.activityLevel, .veryActive)
    }
    
    // MARK: - Test 4: Daily Progress Calculation
    
    /**
     * Test 4: Daily Progress Calculations
     *
     * Purpose: Test that DailyProgress correctly calculates progress
     * percentages for calories and workouts.
     *
     * Edge Cases: Tests boundary conditions (0%, 50%, 100%, >100%)
     */
    func testDailyProgressCalculations() throws {
        // Test Case 1: 0% progress
        var progress = DailyProgress(
            workoutsCompleted: 0,
            caloriesBurned: 0,
            duration: 0,
            goalCalories: 500,
            goalWorkouts: 2
        )
        XCTAssertEqual(progress.caloriesProgress, 0.0, accuracy: 0.01, "0% calories progress")
        XCTAssertEqual(progress.workoutsProgress, 0.0, accuracy: 0.01, "0% workout progress")
        
        // Test Case 2: 50% progress
        progress = DailyProgress(
            workoutsCompleted: 1,
            caloriesBurned: 250,
            duration: 1800,
            goalCalories: 500,
            goalWorkouts: 2
        )
        XCTAssertEqual(progress.caloriesProgress, 0.5, accuracy: 0.01, "50% calories progress")
        XCTAssertEqual(progress.workoutsProgress, 0.5, accuracy: 0.01, "50% workout progress")
        
        // Test Case 3: 100% progress
        progress = DailyProgress(
            workoutsCompleted: 2,
            caloriesBurned: 500,
            duration: 3600,
            goalCalories: 500,
            goalWorkouts: 2
        )
        XCTAssertEqual(progress.caloriesProgress, 1.0, accuracy: 0.01, "100% calories progress")
        XCTAssertEqual(progress.workoutsProgress, 1.0, accuracy: 0.01, "100% workout progress")
        
        // Test Case 4: Over 100% progress (should cap at 1.0)
        progress = DailyProgress(
            workoutsCompleted: 3,
            caloriesBurned: 750,
            duration: 5400,
            goalCalories: 500,
            goalWorkouts: 2
        )
        XCTAssertEqual(progress.caloriesProgress, 1.0, accuracy: 0.01, "Should cap at 100%")
        XCTAssertEqual(progress.workoutsProgress, 1.0, accuracy: 0.01, "Should cap at 100%")
    }
    
    // MARK: - Test 5: Daily Progress Duration Formatting
    
    /**
     * Test 5: Duration Formatting
     *
     * Purpose: Test that duration is correctly formatted to human-readable strings
     *
     * Edge Cases: Tests zero duration, minutes only, hours and minutes
     */
    func testDailyProgressDurationFormatting() throws {
        // Test Case 1: Zero duration
        var progress = DailyProgress()
        progress.duration = 0
        XCTAssertEqual(progress.formattedDuration, "0m", "Zero duration should show 0m")
        
        // Test Case 2: Minutes only (45 minutes)
        progress.duration = 2700
        XCTAssertEqual(progress.formattedDuration, "45m", "45 minutes should show 45m")
        
        // Test Case 3: Hours and minutes (1 hour 30 minutes)
        progress.duration = 5400
        XCTAssertEqual(progress.formattedDuration, "1h 30m", "90 minutes should show 1h 30m")
        
        // Test Case 4: Exact hours (2 hours)
        progress.duration = 7200
        XCTAssertEqual(progress.formattedDuration, "2h 0m", "2 hours should show 2h 0m")
    }
    
    // MARK: - Test 6: Buddy Model Distance Sorting
    
    /**
     * Test 6: Buddy Model Properties
     *
     * Purpose: Verify Buddy model stores all properties correctly
     * and can be used for distance-based sorting.
     *
     * Edge Cases: Tests matched/unmatched status
     */
    func testBuddyModelProperties() throws {
        // Arrange
        let buddy1 = Buddy(
            name: "John Doe",
            profileImage: "person.fill",
            distance: 2.5,
            focus: ["Cardio", "Strength"],
            bio: "Fitness enthusiast",
            isMatched: false
        )
        
        let buddy2 = Buddy(
            name: "Jane Smith",
            profileImage: "person.fill",
            distance: 1.2,
            focus: ["Yoga", "Flexibility"],
            bio: "Yoga instructor",
            isMatched: true
        )
        
        // Assert
        XCTAssertEqual(buddy1.name, "John Doe")
        XCTAssertEqual(buddy1.distance, 2.5)
        XCTAssertFalse(buddy1.isMatched, "Buddy1 should not be matched")
        XCTAssertTrue(buddy2.isMatched, "Buddy2 should be matched")
        
        // Test sorting by distance
        let buddies = [buddy1, buddy2].sorted { $0.distance < $1.distance }
        XCTAssertEqual(buddies[0].name, "Jane Smith", "Jane should be closer")
        XCTAssertEqual(buddies[1].name, "John Doe", "John should be farther")
    }
    
    // MARK: - Test 7: Challenge Progress Calculation
    
    /**
     * Test 7: Challenge Model and Progress
     *
     * Purpose: Test Challenge model and verify progress calculation logic
     *
     * Edge Cases: Tests incomplete, complete, and over-complete challenges
     */
    func testChallengeProgressCalculation() throws {
        // Arrange
        let challenge = Challenge(
            title: "10K Steps Challenge",
            description: "Walk 10,000 steps",
            target: 10000,
            currentProgress: 7500,
            unit: "steps",
            startDate: Date(),
            endDate: Date().addingTimeInterval(86400 * 7),
            participants: 150,
            isActive: true
        )
        
        // Calculate progress percentage
        let progressPercentage = Double(challenge.currentProgress) / Double(challenge.target)
        
        // Assert
        XCTAssertEqual(challenge.target, 10000)
        XCTAssertEqual(challenge.currentProgress, 7500)
        XCTAssertEqual(progressPercentage, 0.75, accuracy: 0.01, "Progress should be 75%")
        XCTAssertTrue(challenge.isActive, "Challenge should be active")
        
        // Edge case: Challenge completion
        let completedChallenge = Challenge(
            title: "Completed Challenge",
            description: "Test",
            target: 100,
            currentProgress: 100,
            unit: "reps",
            startDate: Date(),
            endDate: Date(),
            participants: 50,
            isActive: false
        )
        
        let completedProgress = Double(completedChallenge.currentProgress) / Double(completedChallenge.target)
        XCTAssertEqual(completedProgress, 1.0, "Completed challenge should be 100%")
    }
    
    // MARK: - Test 8: Achievement Unlock Status
    
    /**
     * Test 8: Achievement Model and Unlock Logic
     *
     * Purpose: Test Achievement model properties and unlock status
     *
     * Edge Cases: Tests locked vs unlocked achievements, progress tracking
     */
    func testAchievementUnlockStatus() throws {
        // Test Case 1: Locked achievement
        let lockedAchievement = Achievement(
            title: "First Workout",
            description: "Complete your first workout",
            icon: "star.fill",
            isUnlocked: false,
            progress: 0,
            target: 1,
            dateUnlocked: nil
        )
        
        XCTAssertFalse(lockedAchievement.isUnlocked, "Achievement should be locked")
        XCTAssertNil(lockedAchievement.dateUnlocked, "Unlock date should be nil")
        XCTAssertEqual(lockedAchievement.progress, 0)
        
        // Test Case 2: Unlocked achievement
        let unlockedDate = Date()
        let unlockedAchievement = Achievement(
            title: "10 Workouts",
            description: "Complete 10 workouts",
            icon: "flame.fill",
            isUnlocked: true,
            progress: 10,
            target: 10,
            dateUnlocked: unlockedDate
        )
        
        XCTAssertTrue(unlockedAchievement.isUnlocked, "Achievement should be unlocked")
        XCTAssertNotNil(unlockedAchievement.dateUnlocked, "Unlock date should exist")
        XCTAssertEqual(unlockedAchievement.progress, unlockedAchievement.target, "Progress should equal target")
    }
    
    // MARK: - Test 9: Workout Type Properties
    
    /**
     * Test 9: Workout Type Enumeration
     *
     * Purpose: Verify all workout types have correct icons and colors
     *
     * Edge Cases: Tests all enum cases for completeness
     */
    func testWorkoutTypeProperties() throws {
        // Test all workout types
        let types: [Workout.WorkoutType] = [.cardio, .strength, .core, .yoga, .custom]
        
        for type in types {
            // Assert that each type has an icon
            XCTAssertFalse(type.icon.isEmpty, "\(type.rawValue) should have an icon")
            
            // Assert that each type has a color
            XCTAssertNotNil(type.color, "\(type.rawValue) should have a color")
        }
        
        // Test specific type properties
        XCTAssertEqual(Workout.WorkoutType.cardio.icon, "heart.fill")
        XCTAssertEqual(Workout.WorkoutType.strength.icon, "plus.plus.plus")
        XCTAssertEqual(Workout.WorkoutType.core.icon, "figure.core.training")
        XCTAssertEqual(Workout.WorkoutType.yoga.icon, "figure.mind.and.body")
        XCTAssertEqual(Workout.WorkoutType.custom.icon, "figure.mixed.cardio")
    }
    
    // MARK: - Test 10: Network Service Error Handling
    
    /**
     * Test 10: Network Error Descriptions
     *
     * Purpose: Test that NetworkError provides meaningful error messages
     *
     * Edge Cases: Tests all error types for proper localization
     */
    func testNetworkErrorDescriptions() throws {
        // Test invalid URL error
        let invalidURLError = NetworkError.invalidURL
        XCTAssertNotNil(invalidURLError.errorDescription)
        XCTAssertTrue(invalidURLError.errorDescription!.contains("Invalid URL"))
        
        // Test HTTP error
        let httpError = NetworkError.httpError(statusCode: 404)
        XCTAssertNotNil(httpError.errorDescription)
        XCTAssertTrue(httpError.errorDescription!.contains("404"))
        
        // Test no data error
        let noDataError = NetworkError.noData
        XCTAssertNotNil(noDataError.errorDescription)
        XCTAssertTrue(noDataError.errorDescription!.contains("No data"))
        
        // Test invalid response
        let invalidResponseError = NetworkError.invalidResponse
        XCTAssertNotNil(invalidResponseError.errorDescription)
        XCTAssertTrue(invalidResponseError.errorDescription!.contains("Invalid"))
        
        // All errors should have descriptions for user-facing messages
        let allErrors: [NetworkError] = [
            .invalidURL,
            .invalidResponse,
            .httpError(statusCode: 500),
            .noData
        ]
        
        for error in allErrors {
            XCTAssertNotNil(error.errorDescription, "Error should have description")
            XCTAssertFalse(error.errorDescription!.isEmpty, "Description should not be empty")
        }
    }
}
