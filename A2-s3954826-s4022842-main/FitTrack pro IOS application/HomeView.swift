import SwiftUI

/**
 * Home Dashboard View
 *
 * Displays user's daily progress, motivational content, and quick access to key features.
 * Features include:
 * - Personalized greeting and motivational quote
 * - Weekly activity graph
 * - Daily stats cards
 * - Community highlights
 */
struct HomeView: View {
    @EnvironmentObject var dataManager: UnifiedDataManager
    @EnvironmentObject var workoutManager: WorkoutManager
    @EnvironmentObject var achievementManager: AchievementManager
    @State private var motivationalQuote = "You can have results or excuses, but not both"
    @State private var showingSignOutAlert = false
    @StateObject private var recommendationEngine = ExerciseRecommendationEngine()
    @State private var topRecommendations: [ExerciseRecommendation] = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Header Section
                    headerSection
                    
                    // MARK: - AI Recommendations Section (Moment to Shine!)
                    aiRecommendationsSection
                    
                    // MARK: - Weekly Activity Card
                    weeklyActivityCard
                    
                    // MARK: - Stats Cards
                    statsCardsSection
                    
                    // MARK: - Community Highlights
                    communitySection
                }
                .padding()
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.1), Color.white]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .navigationTitle("FitTrack Pro")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingSignOutAlert = true
                    }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.red)
                    }
                }
            }
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    signOut()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
        .onAppear {
            loadQuote()
            loadRecommendations()
        }
    }
    
    // MARK: - Sign Out Action
    
    /**
     * Sign out the user and return to login screen
     */
    private func signOut() {
        print("🚪 Signing out user...")
        dataManager.firebaseManager.signOut()
        
        // The RootView will automatically detect the authentication change
        // and show the login screen
    }
    
    /**
     * Load motivational quote from REST API
     */
    private func loadQuote() {
        QuoteService.shared.fetchQuoteWithFallback { quote in
            motivationalQuote = "\(quote.text) - \(quote.author)"
        }
    }
    
    /**
     * Load AI-powered exercise recommendations
     */
    private func loadRecommendations() {
        guard let profile = dataManager.userProfile else {
            // Create default profile if not available
            let defaultProfile = UserProfile(
                name: "User",
                email: "user@example.com",
                fitnessGoals: ["General Fitness"],
                currentWeight: 70,
                targetWeight: nil,
                height: 170,
                age: 30,
                activityLevel: .moderatelyActive
            )
            generateRecommendations(for: defaultProfile)
            return
        }
        
        generateRecommendations(for: profile)
    }
    
    private func generateRecommendations(for profile: UserProfile) {
        let recommendations = recommendationEngine.generateRecommendations(
            for: profile,
            workoutHistory: dataManager.workouts,
            workoutDuration: 30
        )
        topRecommendations = Array(recommendations.prefix(3))
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(motivationalQuote)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
            
            Text("Welcome, Tam")
                .font(.title3)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - AI Recommendations Section
    
    private var aiRecommendationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "brain.head.profile")
                        .font(.title3)
                        .foregroundColor(.purple)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("AI Coach Recommendations")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        if recommendationEngine.confidenceScore > 0 {
                            Text("\(Int(recommendationEngine.confidenceScore * 100))% Confidence")
                                .font(.caption2)
                                .foregroundColor(.purple)
                        }
                    }
                }
                
                Spacer()
                
                NavigationLink(destination:
                    WorkoutRecommendationsView()
                        .environmentObject(dataManager)
                ) {
                    Text("View All")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.purple)
                }
            }
            
            if topRecommendations.isEmpty {
                // Loading or empty state
                HStack {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundColor(.purple.opacity(0.6))
                        
                        Text("Tap 'View All' to get personalized recommendations")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    Spacer()
                }
            } else {
                // Show top recommendations
                VStack(spacing: 10) {
                    ForEach(topRecommendations) { recommendation in
                        AIRecommendationCompactCard(recommendation: recommendation)
                    }
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.purple.opacity(0.1),
                    Color.blue.opacity(0.1)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.purple.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Weekly Activity Card
    private var weeklyActivityCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly Activity")
                .font(.headline)
                .fontWeight(.semibold)
            
            // Custom Activity Graph Layout
            ActivityGraphView()
                .frame(height: 120)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Stats Cards Section
    private var statsCardsSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Community Card
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                        Text("99")
                            .fontWeight(.semibold)
                    }
                    HStack {
                        Image(systemName: "person.2.fill")
                            .foregroundColor(.blue)
                        Text("99")
                            .fontWeight(.semibold)
                    }
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.green)
                        Text("+ 3 Invites")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                
                // Steps Card
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                            .frame(width: 60, height: 60)
                        
                        Circle()
                            .trim(from: 0, to: 0.7)
                            .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 60, height: 60)
                            .rotationEffect(.degrees(-90))
                    }
                    
                    Text("Steps")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
            }
            
            // Today's Activity Card
            VStack(alignment: .leading, spacing: 16) {
                Text("Activity (Today)")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Calories Burned")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("222")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.orange)
                        Text("Kcal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Exercise Time")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        HStack(alignment: .bottom, spacing: 4) {
                            Text("15")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                            Text("min")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Image(systemName: "clock.fill")
                            .foregroundColor(.blue)
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        }
    }
    
    // MARK: - Community Section
    private var communitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Community Highlights")
                .font(.headline)
                .fontWeight(.semibold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(achievementManager.achievements.prefix(3)) { achievement in
                        VStack(spacing: 8) {
                            Image(systemName: achievement.icon)
                                .font(.title2)
                                .foregroundColor(achievement.isUnlocked ? .yellow : .gray)
                            
                            Text(achievement.title)
                                .font(.caption)
                                .fontWeight(.medium)
                                .multilineTextAlignment(.center)
                        }
                        .frame(width: 80, height: 80)
                        .background(Color.white)
                        .cornerRadius(8)
                        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 1)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

// MARK: - AI Recommendation Compact Card

/**
 * Compact AI Recommendation Card
 *
 * Displays a single exercise recommendation in compact format for the home page.
 */
struct AIRecommendationCompactCard: View {
    let recommendation: ExerciseRecommendation
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: exerciseIcon)
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [categoryColor, categoryColor.opacity(0.7)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(10)
            
            // Exercise info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(recommendation.exercise.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    // Confidence badge
                    HStack(spacing: 3) {
                        Image(systemName: "sparkles")
                            .font(.caption2)
                        Text("\(Int(recommendation.score * 100))%")
                            .font(.caption2)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(confidenceColor.opacity(0.2))
                    .foregroundColor(confidenceColor)
                    .cornerRadius(4)
                }
                
                HStack(spacing: 12) {
                    Label("\(recommendation.estimatedCalories) cal", systemImage: "flame.fill")
                        .font(.caption2)
                        .foregroundColor(.orange)
                    
                    Label("\(recommendation.estimatedDuration) min", systemImage: "clock.fill")
                        .font(.caption2)
                        .foregroundColor(.blue)
                    
                    if let reason = recommendation.reasons.first {
                        Text("• \(reason)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: .purple.opacity(0.1), radius: 4, x: 0, y: 2)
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
    
    private var confidenceColor: Color {
        switch recommendation.score {
        case 0.8...1.0: return .green
        case 0.6..<0.8: return .blue
        case 0.4..<0.6: return .orange
        default: return .gray
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(UnifiedDataManager())
        .environmentObject(WorkoutManager())
        .environmentObject(AchievementManager())
}
