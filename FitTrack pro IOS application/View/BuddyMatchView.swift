//
//  BuddyMatchView.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//  Modified by Serg
//

import SwiftUI

struct BuddyMatchView: View {
    @EnvironmentObject var buddyManager: BuddyManager
    @State private var currentBuddyIndex = 0
    @State private var offset = CGSize.zero
    @State private var showMatchAnimation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.05), Color.white]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack {
                    if !buddyManager.availableBuddies.isEmpty {
                        // MARK: - Buddy Profile Card with Swipe
                        buddyProfileCardStack
                        
                        // MARK: - Action Buttons
                        actionButtons
                        
                        Spacer()
                    } else {
                        // MARK: - No Buddies Available
                        noBuddiesView
                    }
                }
                .padding()
            }
            .navigationTitle("Find Workout Buddy")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: MatchedBuddiesView()) {
                        Image(systemName: "person.2.fill")
                            .foregroundColor(.purple)
                    }
                }
            }
            .overlay(
                matchAnimationOverlay
            )
        }
    }
    
    // MARK: - Buddy Card Stack
    private var buddyProfileCardStack: some View {
        ZStack {
            
            ForEach(Array(buddyManager.availableBuddies.enumerated()), id: \.element.id) { index, buddy in
                if index >= currentBuddyIndex &&
                   index < currentBuddyIndex + 2 &&
                   index < buddyManager.availableBuddies.count {  // ✅ Add this check
                    
                    buddyProfileCard(buddy: buddy)
                        .offset(x: index == currentBuddyIndex ? offset.width : 0)
                        .scaleEffect(index == currentBuddyIndex ? 1 : 0.95)
                        .rotationEffect(.degrees(index == currentBuddyIndex ? Double(offset.width / 20) : 0))
                        .opacity(index == currentBuddyIndex ? 1 : 0.5)
                        .gesture(
                            index == currentBuddyIndex ? swipeGesture : nil
                        )
                        .zIndex(Double(buddyManager.availableBuddies.count - index))
                        .animation(.spring(), value: offset)
                }
            }
        }
        .frame(height: 550)
    }

    
    // MARK: - Buddy Profile Card
    private func buddyProfileCard(buddy: Buddy) -> some View {
        VStack(spacing: 20) {
            // Profile Image
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.1)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 200, height: 200)
                
                Circle()
                    .fill(Color.blue)
                    .frame(width: 150, height: 150)
                
                Image(systemName: "person.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.white)
            }
            .padding(.top, 30)
            
            // Buddy Information
            VStack(spacing: 12) {
                Text(buddy.name)
                    .font(.title2)
                    .fontWeight(.bold)
                
                HStack {
                    Image(systemName: "location.fill")
                        .foregroundColor(.gray)
                        .font(.caption)
                    Text(String(format: "%.1f km away", buddy.distance))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 8) {
                    Text("Focus:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    HStack(spacing: 8) {
                        ForEach(buddy.focus, id: \.self) { focus in
                            Text(focus)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.2))
                                .foregroundColor(.blue)
                                .cornerRadius(16)
                        }
                    }
                }
                .padding(.top, 4)
                
                Text(buddy.bio)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
            }
        }
        .frame(width: 340, height: 500)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        HStack(spacing: 60) {
            // Dislike/Pass Button
            Button(action: passBuddy) {
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.1))
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: "xmark")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
            }
            
            // Match/Like Button
            Button(action: likeBuddy) {
                ZStack {
                    Circle()
                        .fill(Color.purple)
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: "heart.fill")
                        .font(.title)
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.bottom, 10)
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

    
    // MARK: - Match Animation Overlay
    private var matchAnimationOverlay: some View {
        Group {
            if showMatchAnimation {
                ZStack {
                    Color.black.opacity(0.7)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 30) {
                        Image(systemName: "heart.circle.fill")
                            .font(.system(size: 100))
                            .foregroundColor(.purple)
                            .scaleEffect(showMatchAnimation ? 1.2 : 0.5)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showMatchAnimation)
                        
                        Text("It's a Match!")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("You can now connect with this buddy")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.8))
                        
                        Button(action: {
                            withAnimation {
                                showMatchAnimation = false
                            }
                        }) {
                            Text("Continue")
                                .font(.headline)
                                .foregroundColor(.purple)
                                .padding(.horizontal, 40)
                                .padding(.vertical, 12)
                                .background(Color.white)
                                .cornerRadius(25)
                        }
                        .padding(.top, 30)
                    }
                }
                .transition(.opacity)
            }
        }
    }
    
    // MARK: - Swipe Gesture
    private var swipeGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                offset = value.translation
            }
            .onEnded { value in
                let swipeThreshold: CGFloat = 100
                
                if abs(value.translation.width) > swipeThreshold {
                    if value.translation.width > 0 {
                        // Swiped right - Like
                        likeBuddy()
                    } else {
                        // Swiped left - Pass
                        passBuddy()
                    }
                } else {
                    // Return to center
                    withAnimation(.spring()) {
                        offset = .zero
                    }
                }
            }
    }
    
    // MARK: - Action Methods
    private func likeBuddy() {
        guard currentBuddyIndex < buddyManager.availableBuddies.count else { return }
        
        withAnimation(.easeOut(duration: 0.3)) {
            offset = CGSize(width: 500, height: 0)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            let buddy = buddyManager.availableBuddies[currentBuddyIndex]
            buddyManager.matchWithBuddy(buddy)
            
            withAnimation {
                showMatchAnimation = true
            }
            
            moveToNextBuddy()
        }
    }
    
    private func passBuddy() {
        withAnimation(.easeOut(duration: 0.3)) {
            offset = CGSize(width: -500, height: 0)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            moveToNextBuddy()
        }
    }
    
    private func moveToNextBuddy() {
        offset = .zero
        currentBuddyIndex += 1
    }
}

// MARK: - Matched Buddies View
struct MatchedBuddiesView: View {
    @EnvironmentObject var buddyManager: BuddyManager
    
    var body: some View {
        List {
            ForEach(buddyManager.matchedBuddies) { buddy in
                HStack(spacing: 15) {
                    ZStack {
                        Circle()
                            .fill(Color.purple)
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(buddy.name)
                            .font(.headline)
                        Text(buddy.focus.joined(separator: ", "))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.gray)
                        .font(.caption)
                }
                .padding(.vertical, 8)
            }
        }
        .navigationTitle("Matched Buddies")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    BuddyMatchView()
        .environmentObject(BuddyManager())
}
