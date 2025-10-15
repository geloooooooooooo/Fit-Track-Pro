//
//  ActivityGraphLayout.swift
//  FitTrack pro IOS application
//
//  Created by Tamim on 8/27/25.
//

import SwiftUI

/**
 * Custom Activity Graph Layout
 *
 * This custom layout implements the Layout protocol to create a responsive
 * activity graph that adapts to different screen sizes and orientations.
 * It displays weekly activity data with proper spacing and alignment.
 */
struct ActivityGraphLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 300
        let height = proposal.height ?? 120
        return CGSize(width: width, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let width = bounds.width
        let height = bounds.height
        let barWidth = width / 7 - 8 // 7 days, with spacing
        
        // Place day labels at the bottom
        let dayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        for (index, subview) in subviews.enumerated() {
            if index < 7 { // Day labels
                let x = bounds.minX + CGFloat(index) * (barWidth + 8) + barWidth / 2
                let y = bounds.maxY - 20
                
                subview.place(
                    at: CGPoint(x: x, y: y),
                    proposal: ProposedViewSize(width: barWidth, height: 20)
                )
            } else if index < 14 { // Activity bars
                let barIndex = index - 7
                let x = bounds.minX + CGFloat(barIndex) * (barWidth + 8)
                let barHeight = height * 0.6 // Use 60% of height for bars
                let y = bounds.minY + (height - barHeight) / 2
                
                subview.place(
                    at: CGPoint(x: x, y: y),
                    proposal: ProposedViewSize(width: barWidth, height: barHeight)
                )
            }
        }
    }
}

/**
 * Activity Graph View
 *
 * A complete view that uses the custom ActivityGraphLayout to display
 * weekly activity data with proper styling and animations.
 */
struct ActivityGraphView: View {
    let activityData: [Double] = [0.6, 0.8, 0.4, 0.9, 0.7, 0.5, 0.8]
    let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .pink]
    
    var body: some View {
        ActivityGraphLayout {
            // Day labels
            ForEach(0..<7, id: \.self) { index in
                Text(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][index])
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Activity bars
            ForEach(0..<7, id: \.self) { index in
                VStack {
                    Spacer()
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(colors[index])
                        .frame(height: max(20, activityData[index] * 60))
                        .animation(.easeInOut(duration: 0.5), value: activityData[index])
                }
            }
        }
    }
}

#Preview {
    ActivityGraphView()
        .frame(height: 120)
        .padding()
}
