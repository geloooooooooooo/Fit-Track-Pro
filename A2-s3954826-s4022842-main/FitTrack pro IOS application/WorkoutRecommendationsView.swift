//
//  WorkoutRecommendationsView.swift
//  FitTrack pro IOS application
//
//  UI for ML-powered workout recommendations
//

import SwiftUI

/**
 * Workout Recommendations View
 *
 * Displays personalized exercise recommendations powered by ML.
 * Shows confidence scores, reasons, and allows quick workout creation.
 */
struct WorkoutRecommendationsView: View {
    @StateObject private var recommendationEngine = ExerciseRecommendationEngine()
    @EnvironmentObject var dataManager: UnifiedDataManager
    
    @State private var selectedDuration = 45
    @State private var showingGenerateSheet = false
    
    let durationOptions = [15, 30, 45, 60, 90]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Card
                    headerCard
                    
                    // Recommendations List
                    if recommendationEngine.isProcessing {
                        processingView
                    } else if recommendationEngine.recommendations.isEmpty {
                        emptyStateView
                    } else {
                        recommendationsListView
                    }
                }
                .padding()
            }
            .navigationTitle("AI Recommendations")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Generate") {
                        generateRecommendations()
                    }
                }
            }
            .onAppear {
                if let profile = dataManager.userProfile {
                    generateRecommendations(for: profile)
                }
            }
        }
    }
    
    // MARK: - Header Card
    
    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundColor(.purple)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("ML-Powered Recommendations")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    if recommendationEngine.confidenceScore > 0 {
                        HStack {
                            Text("Confidence:")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text("\(Int(recommendationEngine.confidenceScore * 100))%")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(confidenceColor)
                        }
                    }
                }
                
                Spacer()
            }
            
            // Duration Picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Target Duration")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Picker("Duration", selection: $selectedDuration) {
                    ForEach(durationOptions, id: \.self) { duration in
                        Text("\(duration) min").tag(duration)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
        .padding()
        .background(Color.purple.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Processing View
    
    private var processingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Analyzing your workout data...")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text("Using ML to find perfect exercises for you")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundColor(.purple.opacity(0.6))
            
            Text("Get Personalized Recommendations")
                .font(.headline)
            
            Text("Our ML engine will analyze your workout history and suggest the best exercises for your goals.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                generateRecommendations()
            }) {
                Label("Generate Recommendations", systemImage: "sparkles")
                    .fontWeight(.semibold)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.purple)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .padding(40)
    }
    
    // MARK: - Recommendations List
    
    private var recommendationsListView: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recommended For You")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(recommendationEngine.recommendations.count) exercises")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            ForEach(recommendationEngine.recommendations) { recommendation in
                RecommendationCard(recommendation: recommendation)
            }
        }
    }
    
    // MARK: - Helper Properties
    
    private var confidenceColor: Color {
        let confidence = recommendationEngine.confidenceScore
        if confidence > 0.75 {
            return .green
        } else if confidence > 0.5 {
            return .orange
        } else {
            return .red
        }
    }
    
    // MARK: - Actions
    
    private func generateRecommendations(for profile: UserProfile? = nil) {
        let userProfile = profile ?? dataManager.userProfile ?? UserProfile(
            name: "User",
            email: "user@example.com",
            fitnessGoals: ["General Fitness"],
            currentWeight: 70,
            targetWeight: nil,
            height: 170,
            age: 30,
            activityLevel: .moderatelyActive
        )
        
        let _ = recommendationEngine.generateRecommendations(
            for: userProfile,
            workoutHistory: dataManager.workouts,
            workoutDuration: selectedDuration
        )
    }
    
    private func generateRecommendations() {
        generateRecommendations(for: nil)
    }
}

// MARK: - Recommendation Card

/**
 * Individual recommendation card component
 */
struct RecommendationCard: View {
    let recommendation: ExerciseRecommendation
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                // Exercise icon
                Image(systemName: exerciseIcon)
                    .font(.title2)
                    .foregroundColor(categoryColor)
                    .frame(width: 44, height: 44)
                    .background(categoryColor.opacity(0.15))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(recommendation.exercise.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    HStack {
                        ConfidenceBadge(score: recommendation.score)
                        
                        DifficultyBadge(difficulty: recommendation.exercise.difficulty)
                    }
                }
                
                Spacer()
                
                // Expand button
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        isExpanded.toggle()
                    }
                }) {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                }
            }
            
            // Compact stats
            if !isExpanded {
                HStack(spacing: 16) {
                    StatLabel(icon: "flame.fill", value: "\(recommendation.estimatedCalories) cal", color: .orange)
                    StatLabel(icon: "clock.fill", value: "\(recommendation.estimatedDuration) min", color: .blue)
                }
                .font(.caption)
            }
            
            // Expanded details
            if isExpanded {
                Divider()
                
                VStack(alignment: .leading, spacing: 12) {
                    // Description
                    Text(recommendation.exercise.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    // Stats
                    HStack(spacing: 16) {
                        StatLabel(icon: "flame.fill", value: "\(recommendation.estimatedCalories) cal", color: .orange)
                        StatLabel(icon: "clock.fill", value: "\(recommendation.estimatedDuration) min", color: .blue)
                        StatLabel(icon: "figure.strengthtraining.traditional", value: recommendation.exercise.difficulty.rawValue.capitalized, color: .purple)
                    }
                    .font(.caption)
                    
                    // Muscle groups
                    if !recommendation.exercise.primaryMuscleGroups.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Target Muscles")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                            
                            FlowLayout(spacing: 6) {
                                ForEach(recommendation.exercise.primaryMuscleGroups, id: \.self) { muscle in
                                    Text(muscle.rawValue.capitalized)
                                        .font(.caption2)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.15))
                                        .foregroundColor(.blue)
                                        .cornerRadius(4)
                                }
                            }
                        }
                    }
                    
                    // Reasons
                    if !recommendation.reasons.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Why recommended:")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                            
                            ForEach(recommendation.reasons, id: \.self) { reason in
                                HStack(alignment: .top, spacing: 6) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.caption2)
                                        .foregroundColor(.green)
                                    
                                    Text(reason)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
    
    private var exerciseIcon: String {
        switch recommendation.exercise.category {
        case .cardio: return "figure.run"
        case .strength: return "dumbbell.fill"
        case .core: return "figure.core.training"
        case .flexibility: return "figure.yoga"
        case .compound: return "figure.mixed.cardio"
        }
    }
    
    private var categoryColor: Color {
        switch recommendation.exercise.category {
        case .cardio: return .red
        case .strength: return .blue
        case .core: return .green
        case .flexibility: return .purple
        case .compound: return .orange
        }
    }
}

// MARK: - Supporting Components

/**
 * Confidence Badge Component
 */
struct ConfidenceBadge: View {
    let score: Double
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "sparkles")
                .font(.caption2)
            
            Text(confidenceText)
        }
        .font(.caption2)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(confidenceColor.opacity(0.15))
        .foregroundColor(confidenceColor)
        .cornerRadius(4)
    }
    
    private var confidenceText: String {
        switch score {
        case 0.8...1.0: return "Top Pick"
        case 0.6..<0.8: return "Great Match"
        case 0.4..<0.6: return "Good"
        default: return "Consider"
        }
    }
    
    private var confidenceColor: Color {
        switch score {
        case 0.8...1.0: return .green
        case 0.6..<0.8: return .blue
        case 0.4..<0.6: return .orange
        default: return .gray
        }
    }
}

/**
 * Difficulty Badge Component
 */
struct DifficultyBadge: View {
    let difficulty: ExerciseTemplate.Difficulty
    
    var body: some View {
        Text(difficulty.rawValue.capitalized)
            .font(.caption2)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(difficultyColor.opacity(0.15))
            .foregroundColor(difficultyColor)
            .cornerRadius(4)
    }
    
    private var difficultyColor: Color {
        switch difficulty {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

/**
 * Stat Label Component
 */
struct StatLabel: View {
    let icon: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}

/**
 * Flow Layout for wrapping content
 */
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                     y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: currentX, y: currentY))
                currentX += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }
            
            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

// MARK: - Preview

#Preview {
    WorkoutRecommendationsView()
        .environmentObject(UnifiedDataManager())
}


