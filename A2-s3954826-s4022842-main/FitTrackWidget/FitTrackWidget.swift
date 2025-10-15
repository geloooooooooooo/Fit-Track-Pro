//
//  FitTrackWidget.swift
//  FitTrackWidget
//
//  Widget extension for FitTrack Pro
//  Displays daily workout statistics at a glance
//

import WidgetKit
import SwiftUI

/**
 * Fitness Widget Bundle
 *
 * Main entry point for the widget extension.
 * Configures all available widgets in the app.
 */
@main
struct FitTrackWidgetBundle: WidgetBundle {
    var body: some Widget {
        DailyStatsWidget()
        WeeklyProgressWidget()
    }
}

// MARK: - Daily Stats Widget

/**
 * Daily Stats Widget
 *
 * Shows today's workout progress including:
 * - Workouts completed
 * - Calories burned
 * - Active minutes
 * - Progress toward daily goal
 *
 * Updates: Every 15 minutes or when workout is logged
 */
struct DailyStatsWidget: Widget {
    let kind: String = "DailyStatsWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DailyStatsProvider()) { entry in
            DailyStatsWidgetView(entry: entry)
        }
        .configurationDisplayName("Daily Stats")
        .description("Track your daily workout progress at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Timeline Provider

/**
 * Daily Stats Timeline Provider
 *
 * Provides timeline entries for the widget.
 * Determines when the widget should update its content.
 */
struct DailyStatsProvider: TimelineProvider {
    /// Placeholder entry shown in widget gallery
    func placeholder(in context: Context) -> DailyStatsEntry {
        DailyStatsEntry(
            date: Date(),
            workoutsCompleted: 2,
            caloriesBurned: 350,
            activeMinutes: 45,
            dailyGoal: 500
        )
    }
    
    /// Snapshot for widget gallery and configuration
    func getSnapshot(in context: Context, completion: @escaping (DailyStatsEntry) -> Void) {
        let entry = DailyStatsEntry(
            date: Date(),
            workoutsCompleted: 2,
            caloriesBurned: 350,
            activeMinutes: 45,
            dailyGoal: 500
        )
        completion(entry)
    }
    
    /// Timeline entries for actual widget display
    func getTimeline(in context: Context, completion: @escaping (Timeline<DailyStatsEntry>) -> Void) {
        // Fetch actual data from app group shared container
        let stats = fetchTodayStats()
        
        // Create entry with current data
        let entry = DailyStatsEntry(
            date: Date(),
            workoutsCompleted: stats.workouts,
            caloriesBurned: stats.calories,
            activeMinutes: stats.minutes,
            dailyGoal: 500
        )
        
        // Schedule next update in 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        
        completion(timeline)
    }
    
    /// Fetch today's workout statistics
    /// In production, this would read from App Group shared container
    private func fetchTodayStats() -> (workouts: Int, calories: Int, minutes: Int) {
        // TODO: Read from UserDefaults in App Group
        // let defaults = UserDefaults(suiteName: "group.com.fittrackpro.shared")
        // For now, return sample data
        return (workouts: 1, calories: 250, minutes: 30)
    }
}

// MARK: - Timeline Entry

/**
 * Daily Stats Entry
 *
 * Represents a single timeline entry with workout data.
 */
struct DailyStatsEntry: TimelineEntry {
    let date: Date
    let workoutsCompleted: Int
    let caloriesBurned: Int
    let activeMinutes: Int
    let dailyGoal: Int
    
    /// Progress percentage toward daily calorie goal
    var progress: Double {
        guard dailyGoal > 0 else { return 0 }
        return min(Double(caloriesBurned) / Double(dailyGoal), 1.0)
    }
    
    /// Formatted progress string
    var progressText: String {
        let percent = Int(progress * 100)
        return "\(percent)%"
    }
}

// MARK: - Widget Views

/**
 * Daily Stats Widget View
 *
 * Displays the widget UI based on the timeline entry.
 * Adapts layout for different widget families (small, medium, large).
 */
struct DailyStatsWidgetView: View {
    let entry: DailyStatsEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Small Widget (Compact View)

/**
 * Small Widget View
 *
 * Compact view showing key stats for small widget size.
 * Focus on daily calorie goal progress.
 */
struct SmallWidgetView: View {
    let entry: DailyStatsEntry
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.blue, Color.purple]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 8) {
                // Icon
                Image(systemName: "flame.fill")
                    .font(.title)
                    .foregroundColor(.white)
                
                // Calories burned
                Text("\(entry.caloriesBurned)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("calories")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                
                // Progress
                Text(entry.progressText)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding()
        }
    }
}

// MARK: - Medium Widget (Detailed View)

/**
 * Medium Widget View
 *
 * Detailed view showing all workout stats for medium widget size.
 * Includes workouts, calories, time, and progress ring.
 */
struct MediumWidgetView: View {
    let entry: DailyStatsEntry
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.8), Color.purple.opacity(0.8)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            HStack(spacing: 20) {
                // Progress Ring
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 8)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .trim(from: 0, to: entry.progress)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 2) {
                        Text(entry.progressText)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        Text("goal")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                
                // Stats
                VStack(alignment: .leading, spacing: 12) {
                    StatRow(
                        icon: "figure.run",
                        value: "\(entry.workoutsCompleted)",
                        label: "Workouts"
                    )
                    
                    StatRow(
                        icon: "flame.fill",
                        value: "\(entry.caloriesBurned)",
                        label: "Calories"
                    )
                    
                    StatRow(
                        icon: "clock.fill",
                        value: "\(entry.activeMinutes)",
                        label: "Minutes"
                    )
                }
                
                Spacer()
            }
            .padding()
        }
    }
}

// MARK: - Stat Row Component

/**
 * Stat Row Component
 *
 * Reusable component for displaying a single statistic.
 */
struct StatRow: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.white)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
}

// MARK: - Weekly Progress Widget

/**
 * Weekly Progress Widget
 *
 * Shows weekly workout summary and streaks.
 */
struct WeeklyProgressWidget: Widget {
    let kind: String = "WeeklyProgressWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeeklyProgressProvider()) { entry in
            WeeklyProgressWidgetView(entry: entry)
        }
        .configurationDisplayName("Weekly Progress")
        .description("See your week's workout summary.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

/**
 * Weekly Progress Timeline Provider
 */
struct WeeklyProgressProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeeklyProgressEntry {
        WeeklyProgressEntry(
            date: Date(),
            totalWorkouts: 5,
            totalCalories: 1500,
            totalMinutes: 180,
            weeklyGoal: 2000
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (WeeklyProgressEntry) -> Void) {
        let entry = WeeklyProgressEntry(
            date: Date(),
            totalWorkouts: 5,
            totalCalories: 1500,
            totalMinutes: 180,
            weeklyGoal: 2000
        )
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<WeeklyProgressEntry>) -> Void) {
        let entry = WeeklyProgressEntry(
            date: Date(),
            totalWorkouts: 5,
            totalCalories: 1500,
            totalMinutes: 180,
            weeklyGoal: 2000
        )
        
        // Update once per hour
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        
        completion(timeline)
    }
}

/**
 * Weekly Progress Entry
 */
struct WeeklyProgressEntry: TimelineEntry {
    let date: Date
    let totalWorkouts: Int
    let totalCalories: Int
    let totalMinutes: Int
    let weeklyGoal: Int
    
    var progress: Double {
        guard weeklyGoal > 0 else { return 0 }
        return min(Double(totalCalories) / Double(weeklyGoal), 1.0)
    }
}

/**
 * Weekly Progress Widget View
 */
struct WeeklyProgressWidgetView: View {
    let entry: WeeklyProgressEntry
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.green.opacity(0.8), Color.blue.opacity(0.8)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(alignment: .leading, spacing: 12) {
                Text("This Week")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        StatRow(icon: "figure.run", value: "\(entry.totalWorkouts)", label: "Workouts")
                        StatRow(icon: "flame.fill", value: "\(entry.totalCalories)", label: "Calories")
                        StatRow(icon: "clock.fill", value: "\(entry.totalMinutes)", label: "Minutes")
                    }
                    
                    Spacer()
                    
                    // Progress circle
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 10)
                            .frame(width: 70, height: 70)
                        
                        Circle()
                            .trim(from: 0, to: entry.progress)
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                            .frame(width: 70, height: 70)
                            .rotationEffect(.degrees(-90))
                        
                        Text("\(Int(entry.progress * 100))%")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Previews

#Preview("Small Widget", as: .systemSmall) {
    DailyStatsWidget()
} timeline: {
    DailyStatsEntry(date: Date(), workoutsCompleted: 2, caloriesBurned: 350, activeMinutes: 45, dailyGoal: 500)
    DailyStatsEntry(date: Date(), workoutsCompleted: 3, caloriesBurned: 500, activeMinutes: 75, dailyGoal: 500)
}

#Preview("Medium Widget", as: .systemMedium) {
    DailyStatsWidget()
} timeline: {
    DailyStatsEntry(date: Date(), workoutsCompleted: 2, caloriesBurned: 350, activeMinutes: 45, dailyGoal: 500)
}

#Preview("Weekly Widget", as: .systemMedium) {
    WeeklyProgressWidget()
} timeline: {
    WeeklyProgressEntry(date: Date(), totalWorkouts: 5, totalCalories: 1500, totalMinutes: 180, weeklyGoal: 2000)
}

