//
//  ActivityShareView.swift
//  FitTrack pro IOS application
//
//  UIKit integration: Activity sharing functionality
//  Uses UIActivityViewController wrapped in SwiftUI
//

import SwiftUI
import UIKit

/**
 * Activity Share View
 *
 * Integrates UIKit's UIActivityViewController with SwiftUI.
 * Allows users to share workout achievements via various channels:
 * - Messages, Email, Social Media
 * - Save to Photos
 * - Copy to clipboard
 * - AirDrop to nearby devices
 *
 * ## UIKit Integration
 * This component demonstrates bridging UIKit and SwiftUI using:
 * - `UIViewControllerRepresentable` protocol
 * - Coordinator pattern for delegation
 * - Proper lifecycle management
 * - Type-safe activity items
 *
 * ## Usage Example
 * ```swift
 * @State private var showingShareSheet = false
 *
 * Button("Share Workout") {
 *     showingShareSheet = true
 * }
 * .sheet(isPresented: $showingShareSheet) {
 *     ActivityShareView(activityItems: [workout.shareText, workout.shareImage])
 * }
 * ```
 */
struct ActivityShareView: UIViewControllerRepresentable {
    /// Items to share (text, images, URLs, etc.)
    let activityItems: [Any]
    
    /// Optional activities to exclude from the share sheet
    let excludedActivityTypes: [UIActivity.ActivityType]?
    
    /// Completion handler called when sharing completes or is cancelled
    let completion: ((UIActivity.ActivityType?, Bool, [Any]?, Error?) -> Void)?
    
    // MARK: - Initialization
    
    /**
     * Initialize with items to share
     *
     * - Parameters:
     *   - activityItems: Array of items to share (String, UIImage, URL, etc.)
     *   - excludedActivityTypes: Optional array of activity types to exclude
     *   - completion: Optional completion handler
     */
    init(
        activityItems: [Any],
        excludedActivityTypes: [UIActivity.ActivityType]? = nil,
        completion: ((UIActivity.ActivityType?, Bool, [Any]?, Error?) -> Void)? = nil
    ) {
        self.activityItems = activityItems
        self.excludedActivityTypes = excludedActivityTypes
        self.completion = completion
    }
    
    // MARK: - UIViewControllerRepresentable Implementation
    
    /**
     * Create the UIActivityViewController
     *
     * Called when SwiftUI needs to create the UIKit view controller.
     *
     * - Parameter context: Context providing system-level information
     * - Returns: Configured UIActivityViewController
     */
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        
        controller.excludedActivityTypes = excludedActivityTypes
        controller.completionWithItemsHandler = completion
        
        // Configure for iPad popover presentation
        if let popoverController = controller.popoverPresentationController {
            popoverController.sourceView = context.coordinator.sourceView
            popoverController.permittedArrowDirections = .any
        }
        
        return controller
    }
    
    /**
     * Update the UIActivityViewController
     *
     * Called when SwiftUI state changes. UIActivityViewController
     * is typically presented once and dismissed, so updates are minimal.
     *
     * - Parameters:
     *   - uiViewController: The view controller to update
     *   - context: Context providing system-level information
     */
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // UIActivityViewController doesn't need updates after creation
        // Items are set at initialization and don't change
    }
    
    /**
     * Create the coordinator
     *
     * Coordinator manages the view controller's lifecycle and delegation.
     *
     * - Returns: A new Coordinator instance
     */
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    // MARK: - Coordinator
    
    /**
     * Coordinator Class
     *
     * Manages UIKit view controller lifecycle and delegation.
     * Required for proper integration with SwiftUI.
     */
    class Coordinator: NSObject {
        /// Source view for iPad popover presentation
        let sourceView = UIView()
    }
}

// MARK: - Workout Extensions for Sharing

/**
 * Workout Sharing Extensions
 *
 * Convenience methods for generating shareable content from workouts.
 */
extension Workout {
    /**
     * Generate formatted text for sharing
     *
     * Creates a nicely formatted string describing the workout.
     *
     * - Returns: Shareable workout description
     */
    var shareText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        
        var text = """
        💪 FitTrack Pro Workout Summary
        
        Type: \(type.rawValue)
        Date: \(formatter.string(from: date))
        Duration: \(formattedDuration)
        Calories: \(caloriesBurned) cal 🔥
        
        """
        
        if !exercises.isEmpty {
            text += "Exercises:\n"
            for exercise in exercises {
                text += "• \(exercise.name): \(exercise.sets) sets × \(exercise.reps) reps"
                if let weight = exercise.weight {
                    text += " @ \(Int(weight))kg"
                }
                text += "\n"
            }
        }
        
        text += "\n#FitTrackPro #FitnessGoals #WorkoutComplete"
        
        return text
    }
    
    /**
     * Formatted duration string
     */
    private var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    /**
     * Generate shareable image (placeholder)
     *
     * In a production app, this would generate a custom workout summary image.
     */
    var shareImage: UIImage? {
        // Placeholder: In production, generate custom workout summary card
        // For now, return app icon or workout type icon
        return createWorkoutShareImage()
    }
    
    /**
     * Create a simple workout summary image
     */
    private func createWorkoutShareImage() -> UIImage? {
        let size = CGSize(width: 600, height: 400)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            // Background gradient
            let colors = [
                UIColor.systemBlue.cgColor,
                UIColor.systemPurple.cgColor
            ]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                     colors: colors as CFArray,
                                     locations: [0, 1])!
            context.cgContext.drawLinearGradient(
                gradient,
                start: .zero,
                end: CGPoint(x: size.width, y: size.height),
                options: []
            )
            
            // Title
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 36, weight: .bold),
                .foregroundColor: UIColor.white
            ]
            let title = "Workout Complete! 💪"
            let titleRect = CGRect(x: 50, y: 50, width: size.width - 100, height: 50)
            title.draw(in: titleRect, withAttributes: titleAttributes)
            
            // Stats
            let statsAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .medium),
                .foregroundColor: UIColor.white
            ]
            
            let stats = """
            \(type.rawValue)
            \(caloriesBurned) calories
            \(Int(duration / 60)) minutes
            """
            let statsRect = CGRect(x: 50, y: 150, width: size.width - 100, height: 200)
            stats.draw(in: statsRect, withAttributes: statsAttributes)
            
            // Footer
            let footerAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 18, weight: .regular),
                .foregroundColor: UIColor.white.withAlphaComponent(0.8)
            ]
            let footer = "FitTrack Pro"
            let footerRect = CGRect(x: 50, y: size.height - 60, width: size.width - 100, height: 30)
            footer.draw(in: footerRect, withAttributes: footerAttributes)
        }
    }
}

// MARK: - Challenge Extensions for Sharing

extension Challenge {
    /**
     * Generate shareable text for challenge progress
     */
    var shareText: String {
        let progressPercent = Int((Double(currentProgress) / Double(target)) * 100)
        
        return """
        🏆 Challenge Update - FitTrack Pro
        
        \(title)
        Progress: \(currentProgress)/\(target) \(unit) (\(progressPercent)%)
        Participants: \(participants)
        
        \(description)
        
        #FitTrackPro #FitnessChallenge #KeepGoing
        """
    }
}

// MARK: - Achievement Extensions for Sharing

extension Achievement {
    /**
     * Generate shareable text for unlocked achievement
     */
    var shareText: String {
        return """
        ⭐️ Achievement Unlocked! ⭐️
        
        \(title)
        \(description)
        
        Unlocked on FitTrack Pro 💪
        
        #FitTrackPro #Achievement #FitnessGoals
        """
    }
}

// MARK: - Share Button Component

/**
 * Share Button
 *
 * Reusable SwiftUI component that presents the activity share sheet.
 */
struct ShareButton: View {
    let items: [Any]
    @State private var showingShareSheet = false
    
    var body: some View {
        Button(action: {
            showingShareSheet = true
        }) {
            Label("Share", systemImage: "square.and.arrow.up")
        }
        .sheet(isPresented: $showingShareSheet) {
            ActivityShareView(
                activityItems: items,
                excludedActivityTypes: [
                    .addToReadingList,
                    .assignToContact,
                    .openInIBooks
                ]
            ) { activityType, completed, returnedItems, error in
                if completed {
                    print("Shared via: \(activityType?.rawValue ?? "unknown")")
                } else {
                    print("Share cancelled")
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        let sampleWorkout = Workout(
            type: .cardio,
            duration: 1800,
            caloriesBurned: 350,
            date: Date(),
            notes: "Great morning run!",
            exercises: [
                Exercise(name: "Running", sets: 1, reps: 1, weight: nil, duration: 1800)
            ]
        )
        
        ShareButton(items: [sampleWorkout.shareText])
        
        if let image = sampleWorkout.shareImage {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(height: 200)
                .cornerRadius(12)
        }
    }
    .padding()
}

