//
//  AchievementsView.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//

import SwiftUI

/**
 * Achievements View
 *
 * Displays user achievements and badges with progress tracking and motivational content.
 * Features include:
 * - Badge collection grid
 * - Progress tracking for locked achievements
 * - Achievement details and criteria
 * - Share functionality
 */
struct AchievementsView: View {
    @EnvironmentObject var achievementManager: AchievementManager
    @State private var selectedAchievement: Achievement?
    @State private var showingAchievementDetail = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Achievement Summary
                    achievementSummarySection
                    
                    // MARK: - Badge Collection
                    badgeCollectionSection
                    
                    // MARK: - Recent Achievements
                    recentAchievementsSection
                }
                .padding()
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingAchievementDetail) {
                if let achievement = selectedAchievement {
                    AchievementDetailView(achievement: achievement)
                }
            }
        }
    }
    
    // MARK: - Achievement Summary Section
    private var achievementSummarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Progress")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("\(achievementManager.achievements.filter { $0.isUnlocked }.count)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.yellow)
                    Text("Unlocked")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("\(achievementManager.achievements.count)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    Text("Total")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    let unlockedCount = achievementManager.achievements.filter { $0.isUnlocked }.count
                    let totalCount = achievementManager.achievements.count
                    let completionPercentage = totalCount > 0 ? Int((Double(unlockedCount) / Double(totalCount)) * 100) : 0
                    Text("\(completionPercentage)%")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    Text("Completion")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Overall Progress Bar
            let unlockedCount = achievementManager.achievements.filter { $0.isUnlocked }.count
            let totalCount = achievementManager.achievements.count
            ProgressView(value: Double(unlockedCount), total: Double(totalCount))
                .progressViewStyle(LinearProgressViewStyle(tint: .yellow))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Badge Collection Section
    private var badgeCollectionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Badge Collection")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 16) {
                ForEach(achievementManager.achievements) { achievement in
                    AchievementBadgeView(achievement: achievement) {
                        selectedAchievement = achievement
                        showingAchievementDetail = true
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Recent Achievements Section
    private var recentAchievementsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Achievements")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVStack(spacing: 12) {
                ForEach(achievementManager.achievements.filter { $0.isUnlocked }.prefix(3)) { achievement in
                    RecentAchievementRow(achievement: achievement)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

/**
 * Achievement Badge View
 *
 * Displays individual achievement badges with unlock status and progress indicators.
 */
struct AchievementBadgeView: View {
    let achievement: Achievement
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                // Badge Icon
                ZStack {
                    Circle()
                        .fill(achievement.isUnlocked ? Color.yellow.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: achievement.icon)
                        .font(.title2)
                        .foregroundColor(achievement.isUnlocked ? .yellow : .gray)
                }
                
                // Achievement Title
                Text(achievement.title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                // Progress Indicator (for locked achievements)
                if !achievement.isUnlocked {
                    VStack(spacing: 4) {
                        Text("\(achievement.progress)/\(achievement.target)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        ProgressView(value: Double(achievement.progress), total: Double(achievement.target))
                            .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                            .scaleEffect(0.8)
                    }
                }
            }
            .frame(height: 120)
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/**
 * Recent Achievement Row
 *
 * Displays recently unlocked achievements in a list format.
 */
struct RecentAchievementRow: View {
    let achievement: Achievement
    
    var body: some View {
        HStack(spacing: 12) {
            // Achievement Icon
            Image(systemName: achievement.icon)
                .font(.title2)
                .foregroundColor(.yellow)
                .frame(width: 40, height: 40)
                .background(Color.yellow.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                if let dateUnlocked = achievement.dateUnlocked {
                    Text("Unlocked \(formatDate(dateUnlocked))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

/**
 * Achievement Detail View
 *
 * Displays detailed information about a specific achievement including
 * criteria, progress, and sharing options.
 */
struct AchievementDetailView: View {
    let achievement: Achievement
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Achievement Header
                    VStack(spacing: 16) {
                        // Badge Icon
                        ZStack {
                            Circle()
                                .fill(achievement.isUnlocked ? Color.yellow.opacity(0.2) : Color.gray.opacity(0.1))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: achievement.icon)
                                .font(.system(size: 50))
                                .foregroundColor(achievement.isUnlocked ? .yellow : .gray)
                        }
                        
                        VStack(spacing: 8) {
                            Text(achievement.title)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(achievement.description)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    
                    // Progress Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Progress")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(achievement.progress)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                                Text("Current")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("\(achievement.target)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                                Text("Target")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        ProgressView(value: Double(achievement.progress), total: Double(achievement.target))
                            .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                    
                    // Achievement Status
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Status")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        HStack {
                            Image(systemName: achievement.isUnlocked ? "checkmark.circle.fill" : "clock.fill")
                                .foregroundColor(achievement.isUnlocked ? .green : .orange)
                            
                            Text(achievement.isUnlocked ? "Achievement Unlocked!" : "In Progress")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            
                            Spacer()
                        }
                        
                        if let dateUnlocked = achievement.dateUnlocked {
                            HStack {
                                Image(systemName: "calendar")
                                    .foregroundColor(.blue)
                                Text("Unlocked on \(formatDate(dateUnlocked))")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                    
                    // Share Button (if unlocked)
                    if achievement.isUnlocked {
                        Button(action: shareAchievement) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share Achievement")
                            }
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Achievement Details")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    private func shareAchievement() {
        // Implementation for sharing achievement
        dismiss()
    }
}

#Preview {
    AchievementsView()
        .environmentObject(AchievementManager())
}
