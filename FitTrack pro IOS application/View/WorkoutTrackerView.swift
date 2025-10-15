//
//  WorkoutTrackerView.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//  Modified by Serg
//

import SwiftUI

/**
 * Workout Tracker View
 *
 * Displays workout history, weekly statistics, and provides quick access
 * to log new workouts. Features include:
 * - Weekly summary statistics
 * - Recent workout list
 * - Add workout functionality
 */
struct WorkoutTrackerView: View {
    @EnvironmentObject var workoutManager: WorkoutManager
    @Environment(\.modelContext) private var modelContext

    @State private var showingAddWorkout = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Weekly Summary Card
                    weeklySummaryCard
                    
                    // MARK: - Latest Activity Section
                    latestActivitySection
                }
                .padding()
            }
            .navigationTitle("This Week")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddWorkout = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddWorkout) {
                AddWorkoutView()
                    .environmentObject(workoutManager)
            }
        }
    }
    
    // MARK: - Weekly Summary Card
    private var weeklySummaryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Total this Week")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Duration")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(workoutManager.weeklyStats.formattedDuration)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Text("Calories")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(workoutManager.weeklyStats.totalCalories)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Workouts")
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
    
    // MARK: - Latest Activity Section
    /// Displays recent workout added
    ///
    ///```swift
    ///.sorted(by: {$0.date > $1.date})
    ///```
    /// Sorts workout to displays New Workouts -> Old Workouts
    private var latestActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Latest Activity")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button(action: { showingAddWorkout = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            
            LazyVStack(spacing: 12) {
                ForEach(workoutManager.workouts
                    .sorted(by: {$0.date > $1.date})
                    .prefix(6)) { workout in
                    WorkoutCardView(workout: workout)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}


// Mark: Workout Card View
/// Displays individual workout information in a card format with
struct WorkoutCardView: View {
    let workout: Workout
    
    var body: some View {
        HStack(spacing: 16) {
            // Workout type icon
            Image(systemName: workout.type.icon)
                .font(.title2)
                .foregroundColor(workout.type.color)
                .frame(width: 40, height: 40)
                .background(workout.type.color.opacity(0.1))
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(workout.type.rawValue)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(formatDate(workout.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(workout.caloriesBurned) cal")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.orange)
                
                Text(formatDuration(workout.duration))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.string(from: date)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return "\(minutes)mins \(seconds)sec"
    }
}

#Preview {
    let firebaseManager = FirebaseManager()
    let workoutManager = WorkoutManager(firebaseManager: firebaseManager)
    
    return WorkoutTrackerView()
        .environmentObject(workoutManager)
}

