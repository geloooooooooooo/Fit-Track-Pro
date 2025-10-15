//
//  SplashScreenView.swift
//  FitTrack pro IOS application
//
//  Professional Launch Screen
//

import SwiftUI

/**
 * Splash Screen View
 * 
 * Beautiful animated launch screen shown when app starts
 */
struct SplashScreen: View {
    @State private var isAnimating = false
    @State private var showTitle = false
    
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.2, green: 0.4, blue: 0.9),
                    Color(red: 0.5, green: 0.2, blue: 0.8)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Animated Logo
                ZStack {
                    // Pulsing circle
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isAnimating ? 1.2 : 1.0)
                        .opacity(isAnimating ? 0.3 : 0.6)
                    
                    Circle()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 160, height: 160)
                        .scaleEffect(isAnimating ? 1.1 : 1.0)
                        .opacity(isAnimating ? 0.4 : 0.7)
                    
                    // Main icon
                    Image(systemName: "figure.run.circle.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 120, height: 120)
                        .foregroundColor(.white)
                        .scaleEffect(isAnimating ? 1.0 : 0.8)
                }
                .onAppear {
                    withAnimation(
                        Animation.easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                    ) {
                        isAnimating = true
                    }
                    
                    // Show title after delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        withAnimation(.easeOut(duration: 0.8)) {
                            showTitle = true
                        }
                    }
                }
                
                // App name
                if showTitle {
                    VStack(spacing: 10) {
                        Text("FitTrack Pro")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white)
                            .transition(.opacity)
                        
                        Text("Your Personal Fitness Journey")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                            .transition(.opacity)
                    }
                }
                
                Spacer()
                
                // Loading indicator
                if showTitle {
                    VStack(spacing: 15) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.5)
                        
                        Text("Loading...")
                            .foregroundColor(.white.opacity(0.8))
                            .font(.subheadline)
                    }
                    .padding(.bottom, 60)
                    .transition(.opacity)
                }
            }
        }
    }
}

#Preview {
    SplashScreen()
}

