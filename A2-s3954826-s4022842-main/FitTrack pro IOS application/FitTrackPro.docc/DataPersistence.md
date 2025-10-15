# Data Persistence

Learn how FitTrack Pro manages data using SwiftData and Firebase.

## Overview

FitTrack Pro uses a dual-persistence strategy combining local storage (SwiftData) and cloud storage (Firebase Firestore). This approach provides:

- Fast, offline-first access via SwiftData
- Cloud backup and sync via Firebase
- Seamless data migration between devices
- Resilience against data loss

## Architecture

### Unified Data Manager

The ``UnifiedDataManager`` acts as a coordinator between local and cloud storage:

```swift
@MainActor
class UnifiedDataManager: ObservableObject {
    private let swiftDataManager = SwiftDataManager()
    let firebaseManager = FirebaseManager()
    
    @Published var workouts: [Workout] = []
    @Published var userProfile: UserProfile?
}
```

All data operations go through this single interface, ensuring consistency.

## SwiftData (Local Storage)

### Overview

SwiftData provides persistent, type-safe local storage using Swift's modern macro system.

### Models

SwiftData models are defined with the `@Model` macro:

```swift
@Model
class SwiftDataWorkout {
    var id: UUID
    var type: String
    var duration: TimeInterval
    var caloriesBurned: Int
    var date: Date
    var notes: String
    var exercises: [SwiftDataExercise]
}
```

### Operations

The ``SwiftDataManager`` provides CRUD operations:

#### Create
```swift
func saveWorkout(_ workout: Workout) {
    let swiftDataWorkout = SwiftDataWorkout.fromWorkout(workout)
    modelContext.insert(swiftDataWorkout)
    saveContext()
}
```

#### Read
```swift
func fetchWorkouts() -> [Workout] {
    let descriptor = FetchDescriptor<SwiftDataWorkout>(
        sortBy: [SortDescriptor(\.date, order: .reverse)]
    )
    let swiftDataWorkouts = try modelContext.fetch(descriptor)
    return swiftDataWorkouts.map { $0.toWorkout() }
}
```

#### Update
```swift
func updateWorkout(_ workout: Workout) {
    let descriptor = FetchDescriptor<SwiftDataWorkout>(
        predicate: #Predicate { $0.id == workout.id }
    )
    let results = try modelContext.fetch(descriptor)
    if let existingWorkout = results.first {
        existingWorkout.type = workout.type.rawValue
        // Update other properties...
        saveContext()
    }
}
```

#### Delete
```swift
func deleteWorkout(_ workout: Workout) {
    let descriptor = FetchDescriptor<SwiftDataWorkout>(
        predicate: #Predicate { $0.id == workout.id }
    )
    let results = try modelContext.fetch(descriptor)
    if let workoutToDelete = results.first {
        modelContext.delete(workoutToDelete)
        saveContext()
    }
}
```

### Benefits

- **Type Safety**: Compile-time checking of queries
- **Performance**: Fast local access
- **Offline Support**: Works without internet
- **SwiftUI Integration**: Automatic view updates via `@Query`

## Firebase (Cloud Storage)

### Overview

Firebase Firestore provides real-time cloud storage with automatic synchronization.

### Collections

Data is organized into Firestore collections:

- `workouts`: Workout sessions
- `userProfiles`: User account data
- `achievements`: Unlocked achievements
- `buddies`: Social connections
- `challenges`: Community challenges

### Operations

The ``FirebaseManager`` handles all Firebase interactions:

#### Create/Update
```swift
func saveWorkout(_ workout: Workout) {
    let workoutData: [String: Any] = [
        "id": workout.id.uuidString,
        "type": workout.type.rawValue,
        "duration": workout.duration,
        "caloriesBurned": workout.caloriesBurned,
        "date": workout.date,
        "notes": workout.notes,
        "exercises": workout.exercises.map { /* ... */ },
        "lastUpdated": Date()
    ]
    
    db.collection("workouts")
      .document(workout.id.uuidString)
      .setData(workoutData)
}
```

#### Read
```swift
func fetchWorkouts(completion: @escaping ([Workout]) -> Void) {
    db.collection("workouts")
      .order(by: "date", descending: true)
      .getDocuments { snapshot, error in
          var workouts: [Workout] = []
          for document in snapshot?.documents ?? [] {
              if let workout = self.parseWorkout(from: document) {
                  workouts.append(workout)
              }
          }
          completion(workouts)
      }
}
```

#### Delete
```swift
func deleteWorkout(_ workout: Workout) {
    db.collection("workouts")
      .document(workout.id.uuidString)
      .delete()
}
```

### Benefits

- **Cloud Backup**: Data protected against device loss
- **Cross-Device Sync**: Access data on multiple devices
- **Real-time Updates**: Changes propagate instantly
- **Scalability**: Handles growing data automatically

## Data Synchronization

### Sync Strategy

The ``UnifiedDataManager`` implements a smart sync strategy:

1. **On Launch**: Load from SwiftData (fast)
2. **Background Sync**: Fetch from Firebase
3. **Merge**: Combine local and remote data
4. **Conflict Resolution**: Prefer newer data

```swift
private func syncWithFirebase() {
    firebaseManager.fetchWorkouts { [weak self] firebaseWorkouts in
        self?.mergeWorkouts(local: self?.workouts ?? [], 
                           remote: firebaseWorkouts)
    }
}

private func mergeWorkouts(local: [Workout], remote: [Workout]) {
    var mergedWorkouts = local
    
    for remoteWorkout in remote {
        if let localIndex = mergedWorkouts.firstIndex(
            where: { $0.id == remoteWorkout.id }
        ) {
            // Update existing workout
            mergedWorkouts[localIndex] = remoteWorkout
        } else {
            // Add new workout
            mergedWorkouts.append(remoteWorkout)
        }
    }
    
    workouts = mergedWorkouts.sorted { $0.date > $1.date }
}
```

### Write Operations

When data is modified:

1. Save to SwiftData immediately (fast feedback)
2. Save to Firebase asynchronously (reliable backup)
3. Update UI via `@Published` properties

```swift
func addWorkout(_ workout: Workout) {
    // Local save
    swiftDataManager.saveWorkout(workout)
    workouts.append(workout)
    
    // Cloud save
    firebaseManager.saveWorkout(workout)
}
```

## Authentication

### Firebase Auth

All Firebase operations require authentication:

```swift
func setupFirebaseAuth() {
    firebaseManager.signInAnonymously()
}
```

### Auth State

The ``FirebaseManager`` tracks authentication status:

```swift
@Published var isAuthenticated = false
@Published var currentUser: User?

private func setupAuthListener() {
    authStateListener = Auth.auth()
        .addStateDidChangeListener { [weak self] _, user in
            self?.isAuthenticated = user != nil
            self?.currentUser = user
        }
}
```

### Guest Mode

Users can use the app without creating an account:

- Anonymous authentication
- Local storage only
- Can upgrade to full account later

## Data Models

### Conversion Between Formats

Data is converted between app models and persistence models:

#### SwiftData Conversion

```swift
extension SwiftDataWorkout {
    static func fromWorkout(_ workout: Workout) -> SwiftDataWorkout {
        let swiftDataWorkout = SwiftDataWorkout()
        swiftDataWorkout.id = workout.id
        swiftDataWorkout.type = workout.type.rawValue
        // ... map all properties
        return swiftDataWorkout
    }
    
    func toWorkout() -> Workout {
        return Workout(
            type: Workout.WorkoutType(rawValue: type)!,
            duration: duration,
            caloriesBurned: caloriesBurned,
            // ... map all properties
        )
    }
}
```

#### Firebase Conversion

```swift
private func parseWorkout(from document: QueryDocumentSnapshot) 
    -> Workout? {
    let data = document.data()
    
    guard let idString = data["id"] as? String,
          let id = UUID(uuidString: idString),
          let typeString = data["type"] as? String,
          let type = Workout.WorkoutType(rawValue: typeString)
    else { return nil }
    
    return Workout(type: type, ...)
}
```

## Error Handling

### Graceful Degradation

If Firebase is unavailable:

- App continues working with local data
- Changes are queued for later sync
- User is notified of offline status

```swift
func saveWorkout(_ workout: Workout) {
    // Always save locally
    swiftDataManager.saveWorkout(workout)
    
    // Try to save to cloud
    if firebaseManager.isAuthenticated {
        firebaseManager.saveWorkout(workout)
    } else {
        // Queue for later sync
        pendingSyncs.append(workout)
    }
}
```

### Logging

All persistence operations log for debugging:

```swift
print("Saving workout to Firebase: \(workout.type)")
print("Error fetching workouts: \(error)")
```

## Best Practices

### When to Use SwiftData

- Frequently accessed data
- Offline functionality
- Fast queries and filters
- Privacy-sensitive data

### When to Use Firebase

- User account data
- Cross-device sync
- Social features
- Backup and recovery

### Optimization Tips

1. **Batch Operations**: Group multiple updates
2. **Lazy Loading**: Load data on-demand
3. **Caching**: Reduce redundant fetches
4. **Indexes**: Optimize Firebase queries
5. **Pagination**: Handle large datasets

## Migration

If data schema changes:

### SwiftData Migration

SwiftData handles migrations automatically for many cases. For complex migrations:

```swift
let schema = Schema([
    SwiftDataWorkout.self,
    // ... other models
])

let modelConfiguration = ModelConfiguration(
    schema: schema,
    isStoredInMemoryOnly: false,
    allowsSave: true
)
```

### Firebase Migration

Use server-side functions or migration scripts:

```javascript
// Firebase Cloud Function
exports.migrateWorkouts = functions.https.onCall(async (data, context) => {
    const workouts = await db.collection('workouts').get();
    // Transform data...
});
```

## Testing

### Mock Data Managers

For testing, use mock implementations:

```swift
class MockSwiftDataManager: SwiftDataManager {
    var mockWorkouts: [Workout] = []
    
    override func fetchWorkouts() -> [Workout] {
        return mockWorkouts
    }
}
```

This allows testing without actual database operations.


