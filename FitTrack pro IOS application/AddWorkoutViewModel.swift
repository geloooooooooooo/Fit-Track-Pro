//
//  AddWorkoutViewModel.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//

import Foundation
import SwiftUI

/**
 * Add Workout ViewModel
 *
 * Manages the state and business logic for adding new workouts.
 * Handles form validation, exercise management, and workout creation.
 */
@MainActor
class AddWorkoutViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var selectedWorkoutType: Workout.WorkoutType = .cardio
    @Published var duration: TimeInterval = 0
    @Published var caloriesBurned: Int = 0
    @Published var notes: String = ""
    @Published var exercises: [Exercise] = []
    @Published var isShowingExerciseForm = false
    @Published var newExerciseName = ""
    @Published var newExerciseSets = 1
    @Published var newExerciseReps = 10
    @Published var newExerciseWeight: Double = 0
    @Published var newExerciseDuration: TimeInterval = 0
    
    // MARK: - Validation Properties
    @Published var isValidWorkout: Bool = false
    @Published var validationErrors: [String] = []
    
    // MARK: - Dependencies
    private let workoutManager: WorkoutManager
    
    // MARK: - Initialization
    init(workoutManager: WorkoutManager) {
        self.workoutManager = workoutManager
        validateWorkout()
    }
    
    // MARK: - Public Methods
    func saveWorkout() {
        guard isValidWorkout else { return }
        
        let newWorkout = Workout(
            type: selectedWorkoutType,
            duration: duration,
            caloriesBurned: caloriesBurned,
            date: Date(),
            notes: notes,
            exercises: exercises
        )
        
        workoutManager.addWorkout(newWorkout)
        resetForm()
    }
    
    func addExercise() {
        let newExercise = Exercise(
            name: newExerciseName,
            sets: newExerciseSets,
            reps: newExerciseReps,
            weight: newExerciseWeight > 0 ? newExerciseWeight : nil,
            duration: newExerciseDuration > 0 ? newExerciseDuration : nil
        )
        
        exercises.append(newExercise)
        resetExerciseForm()
        validateWorkout()
    }
    
    func removeExercise(at indexSet: IndexSet) {
        exercises.remove(atOffsets: indexSet)
        validateWorkout()
    }
    
    func resetForm() {
        selectedWorkoutType = .cardio
        duration = 0
        caloriesBurned = 0
        notes = ""
        exercises = []
        resetExerciseForm()
        validateWorkout()
    }
    
    func resetExerciseForm() {
        newExerciseName = ""
        newExerciseSets = 1
        newExerciseReps = 10
        newExerciseWeight = 0
        newExerciseDuration = 0
        isShowingExerciseForm = false
    }
    
    // MARK: - Private Methods
    private func validateWorkout() {
        validationErrors.removeAll()
        
        if duration <= 0 {
            validationErrors.append("Duration must be greater than 0")
        }
        
        if caloriesBurned <= 0 {
            validationErrors.append("Calories burned must be greater than 0")
        }
        
        if newExerciseName.isEmpty && isShowingExerciseForm {
            validationErrors.append("Exercise name cannot be empty")
        }
        
        isValidWorkout = validationErrors.isEmpty && duration > 0 && caloriesBurned > 0
    }
    
    // MARK: - Computed Properties
    var estimatedCalories: Int {
        // Simple estimation based on workout type and duration
        let baseCaloriesPerMinute: Double
        switch selectedWorkoutType {
        case .cardio:
            baseCaloriesPerMinute = 8.0
        case .strength:
            baseCaloriesPerMinute = 5.0
        case .core:
            baseCaloriesPerMinute = 6.0
        case .yoga:
            baseCaloriesPerMinute = 3.0
        case .custom:
            baseCaloriesPerMinute = 4.0
        }
        
        return Int((duration / 60) * baseCaloriesPerMinute)
    }
    
    var canAddExercise: Bool {
        !newExerciseName.isEmpty && newExerciseSets > 0 && newExerciseReps > 0
    }
}
