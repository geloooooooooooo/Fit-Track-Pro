import SwiftUI

/**
 * Add Workout View
 *
 * Form for logging new workouts with comprehensive input fields including:
 * - Workout type selection
 * - Duration tracking
 * - Calorie estimation
 * - Exercise details
 * - Notes and additional information
 */
struct AddWorkoutView: View {
    @EnvironmentObject var dataManager: UnifiedDataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedWorkoutType: Workout.WorkoutType = .cardio
    @State private var duration: TimeInterval = 0
    @State private var calories: Int = 0
    @State private var notes: String = ""
    @State private var sets: Int = 0
    @State private var laps: Int = 0
    @State private var distance: Double = 0
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // MARK: - Workout Summary Card
                    workoutSummaryCard
                    
                    // MARK: - Workout Type Selection
                    workoutTypeSection
                    
                    // MARK: - Duration and Calories
                    durationCaloriesSection
                    
                    // MARK: - Exercise Details
                    exerciseDetailsSection
                    
                    // MARK: - Notes Section
                    notesSection
                }
                .padding()
            }
            .navigationTitle("Log Workout")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveWorkout()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    // MARK: - Workout Summary Card
    private var workoutSummaryCard: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("Duration")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatDuration(duration))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("Calories")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(calories)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("Exercises")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("0")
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
    
    // MARK: - Workout Type Section
    private var workoutTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Workout Type")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(Workout.WorkoutType.allCases, id: \.self) { type in
                    Button(action: { selectedWorkoutType = type }) {
                        HStack {
                            Image(systemName: type.icon)
                                .foregroundColor(selectedWorkoutType == type ? .white : type.color)
                            Text(type.rawValue)
                                .fontWeight(.medium)
                                .foregroundColor(selectedWorkoutType == type ? .white : .primary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedWorkoutType == type ? type.color : Color.gray.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Duration and Calories Section
    private var durationCaloriesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Duration & Calories")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                HStack {
                    Text("Duration (minutes)")
                        .font(.subheadline)
                    Spacer()
                    TextField("0", value: $duration, format: .number)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 80)
                        .keyboardType(.numberPad)
                }
                
                HStack {
                    Text("Estimated Calories")
                        .font(.subheadline)
                    Spacer()
                    TextField("0", value: $calories, format: .number)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 80)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Exercise Details Section
    private var exerciseDetailsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Exercise Details")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                HStack {
                    Text("Sets")
                        .font(.subheadline)
                    Spacer()
                    TextField("0", value: $sets, format: .number)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 80)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Runs")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Laps")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            TextField("0", value: $laps, format: .number)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Distance")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            TextField("0", value: $distance, format: .number)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            Text("km")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Notes Section
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notes")
                .font(.headline)
                .fontWeight(.semibold)
            
            TextField("Eg: Ran 10 Laps, etc", text: $notes, axis: .vertical)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .lineLimit(3...6)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Helper Methods
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    private func saveWorkout() {
        let newWorkout = Workout(
            type: selectedWorkoutType,
            duration: duration * 60, // Convert minutes to seconds
            caloriesBurned: calories,
            date: Date(),
            notes: notes,
            exercises: []
        )
        
        print("💾 Saving workout to UnifiedDataManager...")
        dataManager.addWorkout(newWorkout)
        print("✅ Workout saved! Type: \(selectedWorkoutType.rawValue), Calories: \(calories)")
        dismiss()
    }
}

#Preview {
    AddWorkoutView()
        .environmentObject(UnifiedDataManager())
}
