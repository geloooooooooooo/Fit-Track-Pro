//
//  RootView.swift
//  FitTrack pro IOS application
//
//  Created by Assistant on 10/11/25.
//

import SwiftUI

/**
 * Root View
 *
 * Manages authentication state and shows appropriate screen:
 * - LoginView when user is not authenticated
 * - ContentView when user is authenticated
 */
struct RootView: View {
    @StateObject private var dataManager = UnifiedDataManager()
    @State private var isAuthenticated = false
    @State private var isCheckingAuth = true
    @State private var hasCompletedOnboarding = false
    @State private var hasSeenOnboarding = false
    @State private var showSplash = true
    
    var body: some View {
        Group {
            if showSplash {
                // Beautiful splash screen
                SplashScreen()
                    .onAppear {
                        // Show splash for 2.5 seconds
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation(.easeOut(duration: 0.5)) {
                                showSplash = false
                                checkAuthenticationState()
                            }
                        }
                    }
            } else if isCheckingAuth {
                // Quick loading check
                ProgressView()
                    .scaleEffect(1.5)
            } else if !hasSeenOnboarding {
                // Show onboarding questions FIRST (before login)
                OnboardingView()
                    .environmentObject(dataManager)
            } else if !isAuthenticated {
                // Then show Login/Registration screen
                LoginView()
                    .environmentObject(dataManager)
            } else {
                // Main app content (user is authenticated)
                ContentView()
                    .environmentObject(dataManager)
            }
        }
        .onReceive(dataManager.firebaseManager.$isAuthenticated) { authenticated in
            withAnimation(.easeInOut(duration: 0.3)) {
                isAuthenticated = authenticated
                isCheckingAuth = false
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OnboardingCompleted"))) { _ in
            // When user completes onboarding questions, MUST show login - don't let them skip
            DispatchQueue.main.async {
                withAnimation {
                    hasSeenOnboarding = true
                    // Make sure they're NOT authenticated yet (force login)
                    isAuthenticated = false
                }
                print("🔄 Onboarding completed, MUST create account or sign in...")
            }
        }
    }
    
    private func checkAuthenticationState() {
        // Check if user has seen onboarding before
        hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
        
        // Give Firebase a moment to check existing auth state
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isCheckingAuth = false
        }
    }
}

/**
 * Simple Loading View
 *
 * Shows loading screen while checking authentication (deprecated - use SplashScreen)
 */
struct SimpleLoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "figure.run.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            Text("FitTrack Pro")
                .font(.system(size: 40, weight: .bold))
            
            ProgressView()
                .scaleEffect(1.5)
                .padding(.top, 20)
            
            Text("Loading...")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    RootView()
}

