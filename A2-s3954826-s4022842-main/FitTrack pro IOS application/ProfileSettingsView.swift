//
//  ProfileSettingsView.swift
//  FitTrack pro IOS application
//
//  User profile and settings with sign out functionality
//

import SwiftUI

/**
 * Profile & Settings View
 *
 * Displays user profile information and app settings.
 * Includes sign out functionality.
 */
struct ProfileSettingsView: View {
    @EnvironmentObject var dataManager: UnifiedDataManager
    @State private var showingSignOutAlert = false
    
    var body: some View {
        NavigationView {
            List {
                // MARK: - Profile Section
                Section {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(dataManager.userProfile?.name ?? "Guest User")
                                .font(.title3)
                                .fontWeight(.semibold)
                            
                            Text(dataManager.userProfile?.email ?? "guest@fittrackpro.com")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            if dataManager.firebaseManager.isAuthenticated {
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(Color.green)
                                        .frame(width: 8, height: 8)
                                    Text("Connected")
                                        .font(.caption2)
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Profile")
                }
                
                // MARK: - Stats Section
                Section {
                    HStack {
                        Label("Total Workouts", systemImage: "figure.run")
                        Spacer()
                        Text("\(dataManager.workouts.count)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Label("Total Calories", systemImage: "flame.fill")
                        Spacer()
                        Text("\(calculateTotalCalories()) cal")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Label("Achievements", systemImage: "star.fill")
                        Spacer()
                        Text("\(dataManager.achievements.filter(\.isUnlocked).count)/\(dataManager.achievements.count)")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("Statistics")
                }
                
                // MARK: - Data Section
                Section {
                    HStack {
                        Label("Last Sync", systemImage: "arrow.triangle.2.circlepath")
                        Spacer()
                        if let lastSync = dataManager.lastSyncDate {
                            Text(lastSync, style: .relative)
                                .foregroundColor(.secondary)
                                .font(.caption)
                        } else {
                            Text("Never")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    HStack {
                        Label("Cloud Status", systemImage: "icloud.fill")
                        Spacer()
                        HStack(spacing: 4) {
                            Circle()
                                .fill(dataManager.isOnline ? Color.green : Color.gray)
                                .frame(width: 8, height: 8)
                            Text(dataManager.isOnline ? "Online" : "Offline")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                } header: {
                    Text("Data & Sync")
                }
                
                // MARK: - Account Section
                Section {
                    Button(role: .destructive) {
                        showingSignOutAlert = true
                    } label: {
                        HStack {
                            Spacer()
                            Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                } header: {
                    Text("Account")
                }
            }
            .navigationTitle("Profile & Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    signOut()
                }
            } message: {
                Text("Are you sure you want to sign out? Your data will remain saved in the cloud.")
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func calculateTotalCalories() -> Int {
        dataManager.workouts.reduce(0) { $0 + $1.caloriesBurned }
    }
    
    private func signOut() {
        print("🚪 Signing out user...")
        dataManager.firebaseManager.signOut()
    }
}

#Preview {
    ProfileSettingsView()
        .environmentObject(UnifiedDataManager())
}

