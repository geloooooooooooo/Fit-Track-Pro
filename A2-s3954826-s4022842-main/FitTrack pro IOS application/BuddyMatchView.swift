//
//  BuddyMatchView.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//

import SwiftUI

/**
 * Buddy Match View
 *
 * Displays potential workout buddies with profile cards and matching functionality.
 * Features include:
 * - Buddy profile cards with photos and information
 * - Match/dislike buttons
 * - Distance and focus area display
 */
struct BuddyMatchView: View {
    @EnvironmentObject var buddyManager: BuddyManager
    @State private var currentBuddyIndex = 0
    
    var body: some View {
        NavigationView {
            VStack {
                if !buddyManager.availableBuddies.isEmpty {
                    // MARK: - Buddy Profile Card
                    buddyProfileCard
                    
                    // MARK: - Action Buttons
                    actionButtons
                    
                    Spacer()
                } else {
                    // MARK: - No Buddies Available
                    noBuddiesView
                }
            }
            .padding()
            .navigationTitle("Find Workout Buddy")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Buddy Profile Card
    private var buddyProfileCard: some View {
        let currentBuddy = buddyManager.availableBuddies[currentBuddyIndex]
        
        return VStack(spacing: 20) {
            // Profile Image
            Image(systemName: currentBuddy.profileImage)
                .font(.system(size: 120))
                .foregroundColor(.blue)
                .frame(width: 200, height: 200)
                .background(Color.blue.opacity(0.1))
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.blue.opacity(0.3), lineWidth: 2)
                )
            
            // Buddy Information
            VStack(spacing: 12) {
                Text(currentBuddy.name)
                    .font(.title2)
                    .fontWeight(.bold)
                
                HStack {
                    Image(systemName: "location.fill")
                        .foregroundColor(.gray)
                    Text("\(String(format: "%.1f", currentBuddy.distance)) km away")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 8) {
                    Text("Focus:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    HStack(spacing: 8) {
                        ForEach(currentBuddy.focus, id: \.self) { focus in
                            Text(focus)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(16)
                        }
                    }
                }
                
                Text(currentBuddy.bio)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        HStack(spacing: 40) {
            // Dislike Button
            Button(action: dislikeBuddy) {
                Image(systemName: "xmark")
                    .font(.title)
                    .foregroundColor(.red)
                    .frame(width: 60, height: 60)
                    .background(Color.red.opacity(0.1))
                    .clipShape(Circle())
            }
            
            // Match Button
            Button(action: matchBuddy) {
                Image(systemName: "heart.fill")
                    .font(.title)
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(Color.purple)
                    .clipShape(Circle())
            }
        }
        .padding(.top, 20)
    }
    
    // MARK: - No Buddies View
    private var noBuddiesView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.2.slash")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("No More Buddies Available")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Check back later for new workout buddies in your area!")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    // MARK: - Action Methods
    private func matchBuddy() {
        if currentBuddyIndex < buddyManager.availableBuddies.count {
            let buddy = buddyManager.availableBuddies[currentBuddyIndex]
            buddyManager.matchWithBuddy(buddy)
            
            if currentBuddyIndex >= buddyManager.availableBuddies.count {
                currentBuddyIndex = 0
            }
        }
    }
    
    private func dislikeBuddy() {
        if currentBuddyIndex < buddyManager.availableBuddies.count - 1 {
            currentBuddyIndex += 1
        } else {
            currentBuddyIndex = 0
        }
    }
}

#Preview {
    BuddyMatchView()
        .environmentObject(BuddyManager())
}
