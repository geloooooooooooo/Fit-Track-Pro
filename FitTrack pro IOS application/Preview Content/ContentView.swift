//
// ContentView.swift
// FitTrack pro IOS application
//  Modified by Serg
//

import SwiftUI


struct ContentView: View {
    // MARK: - Environment Objects
    @EnvironmentObject var firebaseManager: FirebaseManager
    @EnvironmentObject var workoutManager: WorkoutManager
    @EnvironmentObject var buddyManager: BuddyManager
    @EnvironmentObject var challengeManager: ChallengeManager
    @EnvironmentObject var achievementManager: AchievementManager
    
    @Environment(\.modelContext) private var modelContext

    @State private var showSplash = true
    
    


    var body: some View {
        ZStack {
            if showSplash {
                SplashScreen()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showSplash = false
                            }
                        }
                    }
            } else {
                Group {
                    if firebaseManager.isAuthenticated {
                        mainAppView
                            .transition(.opacity.combined(with: .scale))
                    } else {
                        LoginView(firebaseManager: firebaseManager)
                            .transition(.opacity)
                    }
                }
                .animation(.easeInOut(duration: 0.3), value: firebaseManager.isAuthenticated)
                .onChange(of: firebaseManager.isAuthenticated) { oldValue, newValue in
                    if newValue && !oldValue {
                        print("🔐 User authenticated - connecting Firebase and loading data")
                        workoutManager.setFirebaseManager(firebaseManager)
                        workoutManager.loadWorkoutsFromFirebase()
                    } else if !newValue && oldValue {
                        print("🚪 User logged out - clearing data")
                        workoutManager.workouts = []
                    }
                }
            }
        }
    }

    
    

    
    
    // MARK: - Main App View
    private var mainAppView: some View {
        TabView {
            // MARK: - Home Dashboard Tab
            HomeView()
                .environmentObject(workoutManager)
                .environmentObject(achievementManager)
                .environmentObject(firebaseManager)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            // MARK: - Workout Tracker Tab
            WorkoutTrackerView()
                .environmentObject(workoutManager)
                .tabItem {
                    Image(systemName: "figure.run")
                    Text("Workouts")
                }
            
            // MARK: - Buddy Match Tab
            BuddyMatchView(
                buddyManager: buddyManager,
                firebaseManager: firebaseManager
            )

                .environmentObject(buddyManager)
                .tabItem {
                    Image(systemName: "person.2.fill")
                    Text("Buddies")
                }
            
            // MARK: - Community Challenges Tab
            CommunityChallengeView()
                .environmentObject(challengeManager)
                .tabItem {
                    Image(systemName: "trophy.fill")
                    Text("Challenges")
                }
            
            // MARK: - Achievements Tab
            AchievementsView()
                .environmentObject(achievementManager)
                .tabItem {
                    Image(systemName: "star.fill")
                    Text("Achievements")
                }
            
            // MARK: - Profile Tab
            ProfileView()
                .environmentObject(firebaseManager)
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }

        }
        .accentColor(Color.purple)
        .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
        .environmentObject(FirebaseManager())
        .environmentObject(WorkoutManager())
        .environmentObject(BuddyManager())
        .environmentObject(ChallengeManager())
        .environmentObject(AchievementManager())
}
