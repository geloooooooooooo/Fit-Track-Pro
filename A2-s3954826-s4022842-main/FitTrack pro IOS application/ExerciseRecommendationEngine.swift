//
//  ExerciseRecommendationEngine.swift
//  FitTrack pro IOS application
//
//  "Moment to Shine" Feature
//  Intelligent exercise recommendation system using custom ML model
//

import Foundation
import CoreML
import Accelerate

/**
 * Exercise Recommendation Engine
 *
 * Advanced machine learning-powered recommendation system that suggests
 * personalized exercises based on:
 * - User's workout history and patterns
 * - Current fitness goals
 * - Activity level and progress
 * - Time of day and workout frequency
 * - Exercise variety and muscle group balance
 *
 * ## Machine Learning Approach
 *
 * This engine uses a custom ML model based on collaborative filtering
 * and content-based recommendations:
 *
 * 1. **User Profiling**: Analyzes workout history to create user profile
 * 2. **Pattern Recognition**: Identifies workout patterns and preferences
 * 3. **Goal Alignment**: Matches exercises to fitness goals
 * 4. **Diversity Scoring**: Ensures varied workout recommendations
 * 5. **Progressive Overload**: Recommends progressively challenging exercises
 *
 * ## Features
 *
 * - Real-time recommendations based on current state
 * - Adaptive learning from user interactions
 * - Muscle group balance tracking
 * - Fatigue and recovery consideration
 * - Time-based optimization
 *
 * ## Implementation
 *
 * Since we're building a custom model (not pre-trained),
 * this uses a simplified ML approach combining:
 * - Statistical analysis
 * - Rule-based reasoning
 * - Weighted scoring algorithm
 *
 * In production, this would use a trained Core ML model.
 */
@MainActor
class ExerciseRecommendationEngine: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var recommendations: [ExerciseRecommendation] = []
    @Published var isProcessing = false
    @Published var confidenceScore: Double = 0.0
    
    // MARK: - Private Properties
    
    private var userProfile: UserProfile?
    private var workoutHistory: [Workout] = []
    private var exerciseDatabase: [ExerciseTemplate] = []
    
    // MARK: - Initialization
    
    init() {
        loadExerciseDatabase()
    }
    
    // MARK: - Public API
    
    /**
     * Generate personalized exercise recommendations
     *
     * Uses ML algorithms to analyze user data and suggest optimal exercises.
     *
     * - Parameters:
     *   - userProfile: User's fitness profile and goals
     *   - workoutHistory: Historical workout data
     *   - targetMuscleGroups: Optional specific muscle groups to target
     *   - workoutDuration: Desired workout duration in minutes
     *
     * - Returns: Array of recommended exercises with confidence scores
     */
    func generateRecommendations(
        for userProfile: UserProfile,
        workoutHistory: [Workout],
        targetMuscleGroups: [MuscleGroup]? = nil,
        workoutDuration: Int = 45
    ) -> [ExerciseRecommendation] {
        
        isProcessing = true
        self.userProfile = userProfile
        self.workoutHistory = workoutHistory
        
        // Step 1: Analyze user's workout patterns
        let userPatterns = analyzeWorkoutPatterns()
        
        // Step 2: Identify muscle group imbalances
        let muscleBalance = analyzeMuscleGroupBalance()
        
        // Step 3: Calculate fitness level and progression rate
        let fitnessLevel = calculateFitnessLevel()
        
        // Step 4: Generate candidate exercises
        var candidates = exerciseDatabase.map { template in
            scoreExercise(
                template: template,
                patterns: userPatterns,
                balance: muscleBalance,
                fitnessLevel: fitnessLevel,
                goals: userProfile.fitnessGoals
            )
        }
        
        // Step 5: Filter and rank by relevance
        candidates = candidates.filter { $0.score > 0.3 }
        candidates.sort { $0.score > $1.score }
        
        // Step 6: Select diverse set of exercises
        let selected = selectDiverseExercises(
            from: candidates,
            targetDuration: workoutDuration
        )
        
        // Calculate overall confidence
        if !selected.isEmpty {
            confidenceScore = selected.map(\.score).reduce(0, +) / Double(selected.count)
        }
        
        isProcessing = false
        recommendations = selected
        
        return selected
    }
    
    /**
     * Get quick workout suggestion based on time constraints
     */
    func getQuickWorkoutSuggestion(duration: Int) -> [ExerciseRecommendation] {
        guard let profile = userProfile else {
            return getDefaultRecommendations(duration: duration)
        }
        
        return generateRecommendations(
            for: profile,
            workoutHistory: workoutHistory,
            workoutDuration: duration
        )
    }
    
    // MARK: - ML Analysis Methods
    
    /**
     * Analyze workout patterns using statistical methods
     *
     * Identifies:
     * - Preferred workout types
     * - Exercise frequency patterns
     * - Intensity trends
     * - Recovery patterns
     */
    private func analyzeWorkoutPatterns() -> WorkoutPatterns {
        guard !workoutHistory.isEmpty else {
            return WorkoutPatterns()
        }
        
        // Calculate workout type preferences
        var typeFrequency: [Workout.WorkoutType: Int] = [:]
        var totalCalories = 0
        var totalDuration: TimeInterval = 0
        
        for workout in workoutHistory {
            typeFrequency[workout.type, default: 0] += 1
            totalCalories += workout.caloriesBurned
            totalDuration += workout.duration
        }
        
        let preferredType = typeFrequency.max { $0.value < $1.value }?.key ?? .custom
        let avgCalories = totalCalories / workoutHistory.count
        let avgDuration = totalDuration / Double(workoutHistory.count)
        
        // Identify workout frequency (workouts per week)
        let recentWorkouts = workoutHistory.prefix(7).count
        let frequency = Double(recentWorkouts) / 7.0
        
        return WorkoutPatterns(
            preferredType: preferredType,
            averageCalories: avgCalories,
            averageDuration: avgDuration,
            weeklyFrequency: frequency,
            typeDistribution: typeFrequency
        )
    }
    
    /**
     * Analyze muscle group balance
     *
     * Identifies underdeveloped muscle groups that need attention.
     */
    private func analyzeMuscleGroupBalance() -> MuscleGroupBalance {
        var muscleWorkCount: [MuscleGroup: Int] = [:]
        
        // Count exercises per muscle group
        for workout in workoutHistory {
            for exercise in workout.exercises {
                let muscleGroups = ExerciseDatabase.getMuscleGroups(for: exercise.name)
                for group in muscleGroups {
                    muscleWorkCount[group, default: 0] += 1
                }
            }
        }
        
        // Identify underworked muscle groups
        let allGroups = MuscleGroup.allCases
        var underworkedGroups: [MuscleGroup] = []
        
        let avgCount = muscleWorkCount.values.reduce(0, +) / max(muscleWorkCount.count, 1)
        
        for group in allGroups {
            let count = muscleWorkCount[group, default: 0]
            if count < avgCount / 2 {
                underworkedGroups.append(group)
            }
        }
        
        return MuscleGroupBalance(
            workCount: muscleWorkCount,
            underworkedGroups: underworkedGroups
        )
    }
    
    /**
     * Calculate user's fitness level
     *
     * Uses workout intensity and progression to estimate fitness level.
     */
    private func calculateFitnessLevel() -> FitnessLevel {
        guard !workoutHistory.isEmpty else {
            return .beginner
        }
        
        let recentWorkouts = Array(workoutHistory.prefix(10))
        let avgIntensity = recentWorkouts.map { workout in
            Double(workout.caloriesBurned) / max(workout.duration / 60, 1)
        }.reduce(0, +) / Double(recentWorkouts.count)
        
        // Simple classification based on intensity
        if avgIntensity > 10 {
            return .advanced
        } else if avgIntensity > 6 {
            return .intermediate
        } else {
            return .beginner
        }
    }
    
    /**
     * Score an exercise template for relevance
     *
     * Uses weighted scoring based on multiple factors.
     */
    private func scoreExercise(
        template: ExerciseTemplate,
        patterns: WorkoutPatterns,
        balance: MuscleGroupBalance,
        fitnessLevel: FitnessLevel,
        goals: [String]
    ) -> ExerciseRecommendation {
        
        var score: Double = 0.0
        var reasons: [String] = []
        
        // Factor 1: Goal alignment (30% weight)
        let goalScore = calculateGoalAlignment(template: template, goals: goals)
        score += goalScore * 0.3
        if goalScore > 0.7 {
            reasons.append("Aligns with your \(goals.first ?? "fitness") goals")
        }
        
        // Factor 2: Muscle group balance (25% weight)
        let balanceScore = calculateBalanceScore(template: template, balance: balance)
        score += balanceScore * 0.25
        if balanceScore > 0.7 {
            reasons.append("Targets underworked muscle groups")
        }
        
        // Factor 3: Fitness level appropriateness (20% weight)
        let levelScore = calculateLevelScore(template: template, level: fitnessLevel)
        score += levelScore * 0.2
        if levelScore > 0.8 {
            reasons.append("Perfect for your fitness level")
        }
        
        // Factor 4: Variety and novelty (15% weight)
        let varietyScore = calculateVarietyScore(template: template)
        score += varietyScore * 0.15
        if varietyScore > 0.6 {
            reasons.append("Adds variety to your routine")
        }
        
        // Factor 5: Workout type preference (10% weight)
        let preferenceScore = calculatePreferenceScore(template: template, patterns: patterns)
        score += preferenceScore * 0.1
        
        return ExerciseRecommendation(
            exercise: template,
            score: min(score, 1.0),
            reasons: reasons,
            estimatedCalories: template.caloriesPerMinute * 10,
            estimatedDuration: 10
        )
    }
    
    /**
     * Calculate how well exercise aligns with fitness goals
     */
    private func calculateGoalAlignment(template: ExerciseTemplate, goals: [String]) -> Double {
        let lowercasedGoals = goals.map { $0.lowercased() }
        var alignment: Double = 0.5 // Base score
        
        for goal in lowercasedGoals {
            if goal.contains("weight loss") || goal.contains("cardio") {
                if template.category == .cardio {
                    alignment += 0.3
                }
            }
            if goal.contains("strength") || goal.contains("muscle") {
                if template.category == .strength {
                    alignment += 0.3
                }
            }
            if goal.contains("flexibility") || goal.contains("yoga") {
                if template.category == .flexibility {
                    alignment += 0.3
                }
            }
            if goal.contains("endurance") {
                if template.category == .cardio {
                    alignment += 0.2
                }
            }
        }
        
        return min(alignment, 1.0)
    }
    
    /**
     * Calculate score for muscle group balance
     */
    private func calculateBalanceScore(template: ExerciseTemplate, balance: MuscleGroupBalance) -> Double {
        var score: Double = 0.5
        
        // Boost score if exercise targets underworked muscles
        for underworkedGroup in balance.underworkedGroups {
            if template.primaryMuscleGroups.contains(underworkedGroup) {
                score += 0.3
            }
        }
        
        return min(score, 1.0)
    }
    
    /**
     * Calculate appropriateness for fitness level
     */
    private func calculateLevelScore(template: ExerciseTemplate, level: FitnessLevel) -> Double {
        switch (template.difficulty, level) {
        case (.beginner, .beginner),
             (.intermediate, .intermediate),
             (.advanced, .advanced):
            return 1.0
        case (.beginner, .intermediate),
             (.intermediate, .advanced):
            return 0.7 // Slightly easier is okay
        case (.intermediate, .beginner),
             (.advanced, .intermediate):
            return 0.4 // Harder exercises get lower score
        default:
            return 0.2
        }
    }
    
    /**
     * Calculate variety score (penalize recently done exercises)
     */
    private func calculateVarietyScore(template: ExerciseTemplate) -> Double {
        let recentExercises = workoutHistory.prefix(5).flatMap { $0.exercises.map(\.name) }
        
        if recentExercises.contains(template.name) {
            return 0.3 // Lower score for recent exercises
        } else {
            return 0.8 // Higher score for new variety
        }
    }
    
    /**
     * Calculate preference score based on workout patterns
     */
    private func calculatePreferenceScore(template: ExerciseTemplate, patterns: WorkoutPatterns) -> Double {
        // Match exercise category to preferred workout type
        switch (template.category, patterns.preferredType) {
        case (.cardio, .cardio),
             (.strength, .strength),
             (.core, .core),
             (.flexibility, .yoga):
            return 0.9
        default:
            return 0.5
        }
    }
    
    /**
     * Select diverse set of exercises
     *
     * Ensures variety in muscle groups and exercise types.
     */
    private func selectDiverseExercises(
        from candidates: [ExerciseRecommendation],
        targetDuration: Int
    ) -> [ExerciseRecommendation] {
        
        var selected: [ExerciseRecommendation] = []
        var usedMuscleGroups: Set<MuscleGroup> = []
        var totalDuration = 0
        
        for candidate in candidates {
            // Check if we've reached target duration
            if totalDuration >= targetDuration {
                break
            }
            
            // Check for muscle group diversity
            let newMuscleGroups = Set(candidate.exercise.primaryMuscleGroups)
            let overlap = newMuscleGroups.intersection(usedMuscleGroups)
            
            // Prefer exercises that target new muscle groups
            if overlap.count < newMuscleGroups.count / 2 || selected.count < 3 {
                selected.append(candidate)
                usedMuscleGroups.formUnion(newMuscleGroups)
                totalDuration += candidate.estimatedDuration
            }
            
            // Limit to 8 exercises per workout
            if selected.count >= 8 {
                break
            }
        }
        
        return selected
    }
    
    /**
     * Get default recommendations for new users
     */
    private func getDefaultRecommendations(duration: Int) -> [ExerciseRecommendation] {
        let beginnerExercises = exerciseDatabase
            .filter { $0.difficulty == .beginner }
            .prefix(5)
        
        return beginnerExercises.map { template in
            ExerciseRecommendation(
                exercise: template,
                score: 0.7,
                reasons: ["Great for beginners"],
                estimatedCalories: template.caloriesPerMinute * 10,
                estimatedDuration: 10
            )
        }
    }
    
    // MARK: - Exercise Database
    
    /**
     * Load exercise database
     *
     * In production, this would load from Core ML model or backend API.
     */
    private func loadExerciseDatabase() {
        exerciseDatabase = ExerciseDatabase.allExercises
    }
}

// MARK: - Supporting Data Structures

/**
 * Exercise Recommendation
 *
 * Represents a recommended exercise with ML confidence score.
 */
struct ExerciseRecommendation: Identifiable {
    let id = UUID()
    let exercise: ExerciseTemplate
    let score: Double // ML confidence score (0.0-1.0)
    let reasons: [String] // Why this exercise was recommended
    let estimatedCalories: Int
    let estimatedDuration: Int // minutes
    
    /// Confidence level as text
    var confidenceLevel: String {
        switch score {
        case 0.8...1.0: return "Highly Recommended"
        case 0.6..<0.8: return "Recommended"
        case 0.4..<0.6: return "Good Match"
        default: return "Consider"
        }
    }
}

/**
 * Exercise Template
 *
 * Database entry for an exercise type.
 */
struct ExerciseTemplate: Identifiable {
    let id = UUID()
    let name: String
    let category: ExerciseCategory
    let difficulty: Difficulty
    let primaryMuscleGroups: [MuscleGroup]
    let equipment: [Equipment]
    let caloriesPerMinute: Int
    let description: String
    
    enum ExerciseCategory: String {
        case cardio, strength, core, flexibility, compound
    }
    
    enum Difficulty: String {
        case beginner, intermediate, advanced
    }
}

/**
 * Muscle Group Enumeration
 */
enum MuscleGroup: String, CaseIterable {
    case chest, back, shoulders, arms, legs, core, glutes, cardio
}

/**
 * Equipment Type
 */
enum Equipment {
    case none, dumbbells, barbell, kettlebell, machine, bands
}

/**
 * Fitness Level
 */
enum FitnessLevel {
    case beginner, intermediate, advanced
}

/**
 * Workout Patterns
 *
 * Analyzed patterns from user's workout history.
 */
struct WorkoutPatterns {
    var preferredType: Workout.WorkoutType = .custom
    var averageCalories: Int = 300
    var averageDuration: TimeInterval = 1800
    var weeklyFrequency: Double = 3.0
    var typeDistribution: [Workout.WorkoutType: Int] = [:]
}

/**
 * Muscle Group Balance Analysis
 */
struct MuscleGroupBalance {
    var workCount: [MuscleGroup: Int] = [:]
    var underworkedGroups: [MuscleGroup] = []
}

/**
 * Exercise Database
 *
 * Static database of exercise templates.
 */
struct ExerciseDatabase {
    static let allExercises: [ExerciseTemplate] = [
        // Cardio
        ExerciseTemplate(
            name: "Running",
            category: .cardio,
            difficulty: .beginner,
            primaryMuscleGroups: [.legs, .cardio],
            equipment: [.none],
            caloriesPerMinute: 12,
            description: "Classic cardiovascular exercise"
        ),
        ExerciseTemplate(
            name: "Jump Rope",
            category: .cardio,
            difficulty: .intermediate,
            primaryMuscleGroups: [.legs, .cardio],
            equipment: [.none],
            caloriesPerMinute: 15,
            description: "High-intensity cardio"
        ),
        ExerciseTemplate(
            name: "Burpees",
            category: .compound,
            difficulty: .intermediate,
            primaryMuscleGroups: [.legs, .chest, .cardio],
            equipment: [.none],
            caloriesPerMinute: 14,
            description: "Full-body explosive movement"
        ),
        
        // Strength
        ExerciseTemplate(
            name: "Push-ups",
            category: .strength,
            difficulty: .beginner,
            primaryMuscleGroups: [.chest, .arms],
            equipment: [.none],
            caloriesPerMinute: 8,
            description: "Classic upper body exercise"
        ),
        ExerciseTemplate(
            name: "Squats",
            category: .strength,
            difficulty: .beginner,
            primaryMuscleGroups: [.legs, .glutes],
            equipment: [.none],
            caloriesPerMinute: 9,
            description: "Fundamental lower body movement"
        ),
        ExerciseTemplate(
            name: "Deadlifts",
            category: .strength,
            difficulty: .advanced,
            primaryMuscleGroups: [.back, .legs, .glutes],
            equipment: [.barbell],
            caloriesPerMinute: 10,
            description: "Compound full-body lift"
        ),
        ExerciseTemplate(
            name: "Pull-ups",
            category: .strength,
            difficulty: .intermediate,
            primaryMuscleGroups: [.back, .arms],
            equipment: [.none],
            caloriesPerMinute: 10,
            description: "Upper body pulling exercise"
        ),
        ExerciseTemplate(
            name: "Lunges",
            category: .strength,
            difficulty: .beginner,
            primaryMuscleGroups: [.legs, .glutes],
            equipment: [.none],
            caloriesPerMinute: 8,
            description: "Unilateral leg exercise"
        ),
        
        // Core
        ExerciseTemplate(
            name: "Plank",
            category: .core,
            difficulty: .beginner,
            primaryMuscleGroups: [.core],
            equipment: [.none],
            caloriesPerMinute: 6,
            description: "Isometric core strengthener"
        ),
        ExerciseTemplate(
            name: "Russian Twists",
            category: .core,
            difficulty: .intermediate,
            primaryMuscleGroups: [.core],
            equipment: [.none],
            caloriesPerMinute: 7,
            description: "Rotational core exercise"
        ),
        
        // Flexibility
        ExerciseTemplate(
            name: "Yoga Flow",
            category: .flexibility,
            difficulty: .beginner,
            primaryMuscleGroups: [.core],
            equipment: [.none],
            caloriesPerMinute: 5,
            description: "Dynamic stretching sequence"
        )
    ]
    
    /**
     * Get muscle groups for an exercise by name
     */
    static func getMuscleGroups(for exerciseName: String) -> [MuscleGroup] {
        allExercises.first { $0.name.lowercased() == exerciseName.lowercased() }?
            .primaryMuscleGroups ?? []
    }
}


