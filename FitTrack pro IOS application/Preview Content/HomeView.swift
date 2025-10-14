import SwiftUI

struct HomeView: View {
    @EnvironmentObject var workoutManager: WorkoutManager
    @EnvironmentObject var achievementManager: AchievementManager
    @EnvironmentObject var firebaseManager: FirebaseManager
    @StateObject private var homeViewModel: HomeViewModel

    // Needed so we can pass environment objects after HomeView is created
    init() {
        _homeViewModel = StateObject(wrappedValue:
            HomeViewModel(
                workoutManager: WorkoutManager(),
                achievementManager: AchievementManager()
            )
        )
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    weeklyActivityCard
                    statsCardsSection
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

            Text("Welcome, Gelo")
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

#if DEBUG
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(WorkoutManager())
            .environmentObject(AchievementManager())
    }
}
#endif
