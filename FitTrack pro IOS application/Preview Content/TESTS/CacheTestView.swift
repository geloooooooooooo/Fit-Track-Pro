import SwiftUI
import SwiftData

struct CachedWorkoutsView: View {
    @Query(sort: \SwiftDataWorkout.date, order: .reverse) var workouts: [SwiftDataWorkout]
    
    var body: some View {
        VStack {
            if workouts.isEmpty {
                Text("No Cached Workout Found")
            } else {
                List(workouts) { workout in
                    Text("\(workout.type) on \(workout.date)")
                }
            }
        }
        .onAppear {
            print("Loaded \(workouts.count) workouts from cache")
        }
    }
}
