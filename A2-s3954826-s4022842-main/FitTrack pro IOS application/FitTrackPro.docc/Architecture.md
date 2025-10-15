# Architecture

Understanding FitTrack Pro's technical architecture and design patterns.

## Overview

FitTrack Pro is built using modern iOS development best practices, following the MVVM (Model-View-ViewModel) architectural pattern with clean separation of concerns.

## MVVM Pattern

### Models

Data structures that represent the core entities of the application:

- ``Workout``: Represents a fitness workout session
- ``Exercise``: Individual exercises within a workout
- ``UserProfile``: User account and preferences
- ``Achievement``: Unlockable milestones
- ``Buddy``: Workout partner connections
- ``Challenge``: Community fitness challenges

### Views

SwiftUI views that compose the user interface:

- ``HomeView``: Dashboard with daily progress
- ``WorkoutTrackerView``: Workout history and statistics
- ``AddWorkoutView``: Form for logging new workouts
- ``BuddyMatchView``: Social features for finding partners
- ``CommunityChallengeView``: Challenge participation
- ``AchievementsView``: Achievement tracking

### ViewModels

Business logic and state management:

- ``HomeViewModel``: Manages home dashboard state
- ``WorkoutTrackerViewModel``: Handles workout list logic
- ``AddWorkoutViewModel``: Workout creation logic

## Component Architecture

### Data Layer

```
UnifiedDataManager
    ├── SwiftDataManager (Local Persistence)
    └── FirebaseManager (Cloud Persistence)
```

The ``UnifiedDataManager`` coordinates between local and cloud storage, providing a single interface for all data operations.

### Network Layer

```
NetworkService (Generic HTTP Client)
    └── QuoteService (Motivational Quotes API)
        └── APIConfiguration (Endpoints & Keys)
```

The networking layer is separated into:
- Generic HTTP client (``NetworkService``)
- Service-specific implementations (``QuoteService``)
- Configuration management (``APIConfiguration``)

### Manager Layer

Specialized managers handle specific domains:

- ``WorkoutManager``: Workout CRUD operations
- ``AchievementManager``: Achievement unlocking logic
- ``BuddyManager``: Social connection management
- ``ChallengeManager``: Challenge participation

## Data Flow

### Adding a Workout

1. User interacts with ``AddWorkoutView``
2. ``AddWorkoutViewModel`` validates input
3. ``UnifiedDataManager`` receives workout
4. Data is saved to both:
   - ``SwiftDataManager`` (local)
   - ``FirebaseManager`` (cloud)
5. UI updates via `@Published` properties

### Fetching Data

1. ``UnifiedDataManager`` fetches from local storage first (fast)
2. Asynchronously syncs with Firebase (accurate)
3. Merges local and remote data
4. Publishes updates to listening views
5. Views re-render automatically (SwiftUI)

## Custom Components

### ActivityGraphLayout

Custom `Layout` protocol implementation for displaying activity statistics in a graph format.

```swift
struct ActivityGraphLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, 
                     subviews: Subviews, 
                     cache: inout ()) -> CGSize
    
    func placeSubviews(in bounds: CGRect, 
                      proposal: ProposedViewSize, 
                      subviews: Subviews, 
                      cache: inout ())
}
```

### Custom Gestures

Sequenced gesture combining long press and drag for workout prioritization:

```swift
LongPressGesture(minimumDuration: 0.5)
    .sequenced(before: DragGesture(minimumDistance: 0))
```

## Dependency Injection

Views receive dependencies through SwiftUI's environment:

```swift
struct ContentView: View {
    @StateObject private var workoutManager = WorkoutManager()
    
    var body: some View {
        HomeView()
            .environmentObject(workoutManager)
    }
}
```

This enables:
- Easy testing with mock data
- Loose coupling between components
- Clear dependency graphs

## Error Handling

### Network Errors

The ``NetworkError`` enum provides type-safe error handling:

```swift
enum NetworkError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case httpError(statusCode: Int)
    case noData
    case decodingError(Error)
}
```

### Data Persistence Errors

Both ``SwiftDataManager`` and ``FirebaseManager`` handle errors gracefully:

- Log errors for debugging
- Provide fallback mechanisms
- Never crash the app
- Show user-friendly messages

## Concurrency

### Main Actor

ViewModels and managers are marked with `@MainActor` to ensure UI updates happen on the main thread:

```swift
@MainActor
class HomeViewModel: ObservableObject {
    @Published var userProfile: UserProfile
    // ...
}
```

### Async/Await

Network calls use Swift's modern concurrency:

```swift
func fetchQuote() async throws -> Quote {
    let (data, _) = try await URLSession.shared.data(from: url)
    return try JSONDecoder().decode(Quote.self, from: data)
}
```

## Testing Strategy

### Unit Tests

Comprehensive unit tests cover:
- Model creation and validation
- ViewModel business logic
- Data manager operations
- Network error handling
- Edge cases and boundary conditions

See ``FitTrack_pro_IOS_applicationTests`` for all test cases.

## Security Considerations

### API Key Management

API keys are stored in `Config.xcconfig` (not committed to Git):

```
ZENQUOTES_BASE_URL = https:/=/zenquotes.io/api
```

### Firebase Security

- Authentication required for all Firebase operations
- Firestore security rules protect user data
- Anonymous auth available for guest users

## Performance Optimizations

### Caching

- Quote service caches responses (5-minute expiration)
- SwiftData provides fast local access
- Firebase queries are optimized with indexes

### Lazy Loading

- Workout lists use `LazyVStack` for efficient scrolling
- Images load on-demand
- Data is paginated where appropriate

## Scalability

The architecture supports scaling through:

- Modular component design
- Clear separation of concerns
- Protocol-oriented programming
- Dependency injection
- Stateless service layers


