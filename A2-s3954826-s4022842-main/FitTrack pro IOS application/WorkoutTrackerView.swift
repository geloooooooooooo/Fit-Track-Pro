//
//  WorkoutTrackerView.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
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
    @EnvironmentObject var dataManager: UnifiedDataManager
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
                    .environmentObject(dataManager)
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
                    Text(dataManager.weeklyStats.formattedDuration)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Text("Calories")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(dataManager.weeklyStats.totalCalories)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Workouts")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(dataManager.weeklyStats.workoutCount)")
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
                ForEach(dataManager.workouts.prefix(6)) { workout in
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

/**
 * Workout Card View
 *
 * Displays individual workout information in a card format with
 * workout type, calories, duration, and date.
 *
 * ## Custom Gesture Implementation
 * Features a sequenced gesture combining:
 * 1. Long Press (0.5 seconds) - Activates the card for interaction
 * 2. Simultaneous Drag - Allows dragging to mark as favorite/priority
 *
 * This provides enhanced UX by preventing accidental drags while
 * allowing power users to quickly prioritize workouts.
 */
struct WorkoutCardView: View {
    let workout: Workout
    
    // Gesture state tracking
    @State private var isLongPressActive = false
    @State private var dragOffset: CGSize = .zero
    @State private var isPriority = false
    @GestureState private var isDetectingLongPress = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Priority indicator (appears after gesture)
            if isPriority {
                Image(systemName: "star.fill")
                    .font(.caption)
                    .foregroundColor(.yellow)
                    .transition(.scale.combined(with: .opacity))
            }
            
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
            
            // UIKit Share Button Integration
            ShareButton(items: [workout.shareText, workout.shareImage].compactMap { $0 })
                .font(.caption)
                .foregroundColor(.blue)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isLongPressActive ? Color.blue.opacity(0.1) : Color.gray.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isLongPressActive ? Color.blue : Color.clear, lineWidth: 2)
        )
        .scaleEffect(isLongPressActive ? 1.05 : 1.0)
        .offset(dragOffset)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isLongPressActive)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: dragOffset)
        .gesture(customSequencedGesture)
    }
    
    // MARK: - Custom Sequenced Gesture
    
    /**
     * Custom Sequenced Gesture
     *
     * Combines long press with simultaneous drag gesture.
     * This creates an advanced interaction pattern:
     *
     * 1. User performs long press (0.5s minimum duration)
     * 2. Card highlights and scales up slightly
     * 3. While maintaining press, user can drag card right
     * 4. Dragging right past threshold marks workout as priority
     * 5. Releasing returns card to position and shows star badge
     *
     * ## UX Benefits:
     * - Prevents accidental activations
     * - Provides clear visual feedback
     * - Enables quick workout prioritization
     * - Feels natural and responsive
     *
     * ## Implementation:
     * Uses `.sequenced()` to combine long press THEN simultaneous drag
     */
    private var customSequencedGesture: some Gesture {
        // Step 1: Long Press Gesture (must be completed first)
        let longPress = LongPressGesture(minimumDuration: 0.5)
            .updating($isDetectingLongPress) { currentState, gestureState, _ in
                gestureState = currentState
            }
            .onEnded { _ in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isLongPressActive = true
                }
            }
        
        // Step 2: Drag Gesture (simultaneous with long press after activation)
        let drag = DragGesture(minimumDistance: 0)
            .onChanged { value in
                // Only allow horizontal dragging
                if isLongPressActive {
                    dragOffset = CGSize(
                        width: min(max(value.translation.width, -50), 150),
                        height: 0
                    )
                }
            }
            .onEnded { value in
                // If dragged significantly to the right, mark as priority
                if value.translation.width > 100 {
                    withAnimation(.spring()) {
                        isPriority.toggle()
                    }
                }
                
                // Reset state
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    dragOffset = .zero
                    isLongPressActive = false
                }
            }
        
        // Combine gestures sequentially: long press must complete before drag works
        return longPress.sequenced(before: drag)
    }
    
    // MARK: - Helper Methods
    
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
    WorkoutTrackerView()
        .environmentObject(UnifiedDataManager())
}
