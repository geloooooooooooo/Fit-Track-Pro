//
//  WorkoutTrackerViewModel.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//

import Foundation
import SwiftUI

/**
 * Workout Tracker ViewModel
 *
 * Manages the state and business logic for the WorkoutTrackerView.
 * Handles workout history, statistics, and filtering.
 */
@MainActor
class WorkoutTrackerViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var selectedTimeframe: TimeFrame = .week
    @Published var filteredWorkouts: [Workout] = []
    @Published var statistics: WorkoutStatistics
    @Published var isLoading: Bool = false
    
    // MARK: - Dependencies
    private let workoutManager: WorkoutManager
    
    // MARK: - Initialization
    init(workoutManager: WorkoutManager) {
        self.workoutManager = workoutManager
        self.statistics = WorkoutStatistics()
        
        setupWorkoutObserver()
        updateData()
    }
    
    // MARK: - Public Methods
    func changeTimeframe(_ timeframe: TimeFrame) {
        selectedTimeframe = timeframe
        updateData()
    }
    
    func refreshData() {
        isLoading = true
        updateData()
        isLoading = false
    }
    
    func deleteWorkout(at indexSet: IndexSet) {
        let workoutsToDelete = indexSet.map { filteredWorkouts[$0] }
        for workout in workoutsToDelete {
            if let index = workoutManager.workouts.firstIndex(where: { $0.id == workout.id }) {
                workoutManager.workouts.remove(at: index)
            }
        }
        updateData()
    }
    
    // MARK: - Private Methods
    private func setupWorkoutObserver() {
        // Observe changes to workout manager
        workoutManager.$workouts
            .sink { [weak self] _ in
                self?.updateData()
            }
            .store(in: &cancellables)
    }
    
    private func updateData() {
        filterWorkouts()
        calculateStatistics()
    }
    
    private func filterWorkouts() {
        let calendar = Calendar.current
        let now = Date()
        
        let startDate: Date
        switch selectedTimeframe {
        case .week:
            startDate = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        case .month:
            startDate = calendar.dateInterval(of: .month, for: now)?.start ?? now
        case .year:
            startDate = calendar.dateInterval(of: .year, for: now)?.start ?? now
        case .all:
            startDate = Date.distantPast
        }
        
        filteredWorkouts = workoutManager.workouts
            .filter { $0.date >= startDate }
            .sorted { $0.date > $1.date }
    }
    
    private func calculateStatistics() {
        let totalDuration = filteredWorkouts.reduce(0) { $0 + $1.duration }
        let totalCalories = filteredWorkouts.reduce(0) { $0 + $1.caloriesBurned }
        let workoutCount = filteredWorkouts.count
        
        // Calculate average duration
        let averageDuration = workoutCount > 0 ? totalDuration / Double(workoutCount) : 0
        
        // Calculate average calories
        let averageCalories = workoutCount > 0 ? totalCalories / workoutCount : 0
        
        // Calculate most popular workout type
        let workoutTypeCounts = Dictionary(grouping: filteredWorkouts, by: { $0.type })
        let mostPopularType = workoutTypeCounts.max { $0.value.count < $1.value.count }?.key
        
        statistics = WorkoutStatistics(
            totalDuration: totalDuration,
            totalCalories: totalCalories,
            workoutCount: workoutCount,
            averageDuration: averageDuration,
            averageCalories: averageCalories,
            mostPopularType: mostPopularType
        )
    }
    
    private var cancellables = Set<AnyCancellable>()
}

// MARK: - Supporting Data Structures
enum TimeFrame: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
    case all = "All Time"
}

struct WorkoutStatistics {
    var totalDuration: TimeInterval = 0
    var totalCalories: Int = 0
    var workoutCount: Int = 0
    var averageDuration: TimeInterval = 0
    var averageCalories: Int = 0
    var mostPopularType: Workout.WorkoutType?
    
    var formattedTotalDuration: String {
        let hours = Int(totalDuration) / 3600
        let minutes = Int(totalDuration) % 3600 / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    var formattedAverageDuration: String {
        let hours = Int(averageDuration) / 3600
        let minutes = Int(averageDuration) % 3600 / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Combine Import
import Combine
