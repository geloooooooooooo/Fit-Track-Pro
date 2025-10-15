//
//  CommunityChallengeView.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//

import SwiftUI

/**
 * Community Challenge View
 *
 * Displays community challenges, allows users to participate in fitness challenges,
 * and track their progress. Features include:
 * - Active challenges list
 * - Challenge participation
 * - Progress tracking
 * - Community leaderboards
 */
struct CommunityChallengeView: View {
    @EnvironmentObject var challengeManager: ChallengeManager
    @Environment(\.modelContext) private var modelContext

    @State private var selectedChallenge: Challenge?
    @State private var showingChallengeDetail = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Active Challenges Section
                    activeChallengesSection
                    
                    // MARK: - Challenge Categories
                    challengeCategoriesSection
                    
                    // MARK: - Leaderboard Section
                    leaderboardSection
                }
                .padding()
            }
            .navigationTitle("Challenges")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingChallengeDetail) {
                if let challenge = selectedChallenge {
                    ChallengeDetailView(challenge: challenge)
                        .environmentObject(challengeManager)
                }
            }
        }
    }
    
    // MARK: - Active Challenges Section
    private var activeChallengesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Active Challenges")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVStack(spacing: 12) {
                ForEach(challengeManager.activeChallenges) { challenge in
                    ChallengeCardView(challenge: challenge) {
                        selectedChallenge = challenge
                        showingChallengeDetail = true
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Challenge Categories Section
    private var challengeCategoriesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Challenge Categories")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ChallengeCategoryCard(title: "Cardio", icon: "heart.fill", color: .red, count: 5)
                ChallengeCategoryCard(title: "Strength", icon: "dumbbell.fill", color: .blue, count: 3)
                ChallengeCategoryCard(title: "Flexibility", icon: "figure.yoga", color: .purple, count: 2)
                ChallengeCategoryCard(title: "Endurance", icon: "figure.run", color: .green, count: 4)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Leaderboard Section
    private var leaderboardSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top Performers")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                ForEach(1...5, id: \.self) { rank in
                    LeaderboardRow(rank: rank, name: "User \(rank)", score: 1000 - (rank * 100))
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Challenge Card View
struct ChallengeCardView: View {
    let challenge: Challenge
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(challenge.title)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text(challenge.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(challenge.participants)")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        Text("participants")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Progress Bar
                ProgressView(value: Double(challenge.currentProgress), total: Double(challenge.target))
                    .progressViewStyle(LinearProgressViewStyle(tint: .green))
                
                HStack {
                    Text("\(challenge.currentProgress)/\(challenge.target) \(challenge.unit)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(Int((Double(challenge.currentProgress) / Double(challenge.target)) * 100))%")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Challenge Category Card
struct ChallengeCategoryCard: View {
    let title: String
    let icon: String
    let color: Color
    let count: Int
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
            
            Text("\(count) challenges")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

// MARK: - Leaderboard Row
struct LeaderboardRow: View {
    let rank: Int
    let name: String
    let score: Int
    
    var body: some View {
        HStack {
            Text("#\(rank)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(rank <= 3 ? .yellow : .secondary)
                .frame(width: 30)
            
            Text(name)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            Text("\(score) pts")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Challenge Detail View
struct ChallengeDetailView: View {
    let challenge: Challenge
    @EnvironmentObject var challengeManager: ChallengeManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Challenge Info
                    VStack(alignment: .leading, spacing: 16) {
                        Text(challenge.title)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(challenge.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Target")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(challenge.target) \(challenge.unit)")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Participants")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(challenge.participants)")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                    
                    // Progress Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Your Progress")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        ProgressView(value: Double(challenge.currentProgress), total: Double(challenge.target))
                            .progressViewStyle(LinearProgressViewStyle(tint: .green))
                        
                        HStack {
                            Text("\(challenge.currentProgress)/\(challenge.target) \(challenge.unit)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Text("\(Int((Double(challenge.currentProgress) / Double(challenge.target)) * 100))%")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                }
                .padding()
            }
            .navigationTitle("Challenge Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    CommunityChallengeView()
        .environmentObject(ChallengeManager())
}
