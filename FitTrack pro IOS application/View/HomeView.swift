import SwiftUI

struct HomeView: View {
    @EnvironmentObject var workoutManager: WorkoutManager
    @EnvironmentObject var achievementManager: AchievementManager
    @EnvironmentObject var firebaseManager: FirebaseManager
    @StateObject private var homeViewModel: HomeViewModel
    @Environment(\.modelContext) private var modelContext


    // Needed so we can pass environment objects after HomeView is created
    init() {
        _homeViewModel = StateObject(wrappedValue:
            HomeViewModel(
                workoutManager: WorkoutManager(),
                achievementManager: AchievementManager()
            )
        )
    }

    /// Layout display
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    stepCard
                    statsCardsSection
                    weeklyActivityCard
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
            .onAppear {
                // Optional: Replace local managers with shared ones if needed
                Task {
                    await homeViewModel.fetchZenQuote()
                }
            }
        }
    }

    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(homeViewModel.motivationalQuote)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)

            Text("Welcome, \(firebaseManager.currentUserProfile?.name ?? "User")")

                .font(.title3)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    firebaseManager.signOut()
                }) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .foregroundColor(.purple)
                }
            }
        }
    }

    // MARK: - Weekly Activity Graph
    
    /// Sample graph display of different workout type
    ///
    /// Graph image display ``ActivityGraphView`` is fetched from ``ActivityGraphLayout`` which is static at the moment and would develop it futher in the future
    private var weeklyActivityCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly Activity")
                .font(.headline)
                .fontWeight(.semibold)

            ActivityGraphView()
                .frame(height: 120)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Weekly Activity
    
    /// Fetched weekly activities from ``WorkoutTrackerView`` data
    ///
    /// I have not renamed the var name to Weekly Activity since it doesnt really matter that much at the moment
    private var stepCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Activities this Week")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Exercise Time")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(workoutManager.weeklyStats.formattedDuration)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Text("Calories Burned")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(workoutManager.weeklyStats.totalCalories) kcal")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Workouts Done")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(workoutManager.weeklyStats.workoutCount)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }

    // MARK: - Stats Cards Section
    
    /// Displays number of likes, matches, and friend request
    ///
    /// Displays static data at the moment due to the complexity of data if its added at this stage
    private var statsCardsSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Community Card
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "heart.fill").foregroundColor(.red)
                        Text("99").fontWeight(.semibold)
                    }
                    HStack {
                        Image(systemName: "person.2.fill").foregroundColor(.blue)
                        Text("99").fontWeight(.semibold)
                    }
                    HStack {
                        Image(systemName: "plus.circle.fill").foregroundColor(.green)
                        Text("+ 3 Invites").fontWeight(.semibold)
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

            
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        }
    }

    // MARK: - Community Section
    /// Displays community challenges that users can participate in or have participate/completed
    ///
    /// Static at the moment due to the complexity of implmentation and amount of data needs to be stored.
    ///
    /// Completed challenges awards medal which would be added to the achievement page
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

#if DEBUG
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(WorkoutManager())
            .environmentObject(AchievementManager())
    }
}
#endif
