# FitTrack Pro - iOS App Assignment


## Project Information

- **App Name:** FitTrack Pro
- **Group Members:** Tamim Saadat (s4012842) & Serg Angelo Torres (s3954826)
- **GitHub Repository:** https://github.com/rmit-iPSE-s2-2025/A2-s3954826-s4022842
- **MIRO Board:** https://miro.com/app/board/uXjVJHUPjZo=/
- **Course:** COSC2471/3139 iPhone Software Engineering
- **Assignment:** A2 - Complete iOS SwiftUI & Software Engineering (SE) Artefacts
- **Due Date:** October 5, 2025

---

## 📋 Project Overview

FitTrack Pro is a **production-ready** fitness tracking iOS application that combines essential workout tracking with advanced AI-powered features. Built entirely with SwiftUI, the app demonstrates professional iOS development practices including MVVM architecture, dual persistence strategy (local + cloud), REST API integration, custom gestures, and machine learning recommendations.

### 🎯 **What Makes FitTrack Pro Special:**

- **AI-Powered Recommendations**: Custom ML engine analyzes workout patterns and suggests personalized exercises
- **Professional UX**: Custom gestures, smooth animations, and Apple HIG compliance
- **Social Features**: Connect with workout buddies and join community challenges
- **Home Screen Widgets**: View stats at a glance without opening the app
- **Cross-Platform Sharing**: Share achievements via UIKit integration

---



## Key Features

### **Core Features**

#### 1. 🏠 **Home Dashboard**
- Daily progress tracking with visual rings
- Real-time motivational quotes from REST API
- **AI Coach recommendations** with confidence scores
- Weekly activity graph
- Quick stats overview
- Sign out functionality

#### 2. 💪 **Workout Tracker**
- Weekly statistics summary (duration, calories, workout count)
- Recent workout history with custom cards
- **Custom sequenced gesture**: Long-press + drag to prioritize workouts
- **Share functionality**: UIKit integration for social sharing
- Add workout quick action

#### 3. ➕ **Add Workout**
- Multiple workout types (Cardio, Strength, Core, Yoga, Custom)
- Duration and calorie tracking
- Exercise details (sets, reps, weight, distance)
- Notes and additional information
- Real-time summary preview

#### 4. 👥 **Buddy Match**
- Find nearby workout partners
- Filter by fitness goals and focus areas
- Distance-based sorting
- Match requests and connections
- Profile browsing

#### 5. 🏆 **Community Challenges**
- Active fitness challenges
- Progress tracking with visual indicators
- Participant count and leaderboards
- Join/leave functionality
- Challenge history

#### 6. ⭐ **Achievements**
- Unlock milestones and badges
- Progress tracking toward goals
- Achievement history
- Visual celebrations

#### 7. 🧠 **AI Coach** (Moment to Shine Feature)
- **Machine Learning-powered recommendations**
- Multi-factor scoring algorithm:
  - Goal alignment (30% weight)
  - Muscle group balance (25% weight)
  - Fitness level appropriateness (20% weight)
  - Exercise variety (15% weight)
  - Personal preferences (10% weight)
- Confidence scores for each recommendation
- Detailed explanations of why exercises are suggested
- Progressive difficulty adaptation
- Muscle balance detection
- Time-optimized workout planning
- **Shown prominently on Home page**

#### 8. 👤 **Profile & Settings**
- User profile display
- Total statistics (workouts, calories, achievements)
- Cloud sync status
- Last sync time
- Sign out with confirmation

---

##  Architecture

### **MVVM (Model-View-ViewModel) Pattern**

```
┌─────────────────────────────────────────────┐
│              Views (SwiftUI)                 │
│  HomeView, WorkoutTrackerView, etc.         │
└─────────────────┬───────────────────────────┘
                  │ @Published properties
                  │ User actions
┌─────────────────▼───────────────────────────┐
│           ViewModels (Business Logic)        │
│  HomeViewModel, WorkoutTrackerViewModel     │
└─────────────────┬───────────────────────────┘
                  │ Data operations
┌─────────────────▼───────────────────────────┐
│         Unified Data Manager                 │
│  (Coordinates local + cloud persistence)    │
├─────────────────┬───────────────────────────┤
│  SwiftData      │      Firebase             │
│  (Local)        │      (Cloud)              │
└─────────────────┴───────────────────────────┘
```

### **Data Flow Architecture**

```
User Adds Workout
    ↓
AddWorkoutView
    ↓
UnifiedDataManager
    ├─→ SwiftDataManager.saveWorkout()  [FAST - Local]
    └─→ FirebaseManager.saveWorkout()   [RELIABLE - Cloud]
    ↓
UI Updates via @Published properties
```

---

## 🛠️ Technical Stack

### **Frameworks & Technologies**
- **UI Framework**: SwiftUI (iOS 17.5+)
- **Language**: Swift 5.9
- **Architecture**: MVVM (Model-View-ViewModel)
- **Local Persistence**: SwiftData with @Model macros
- **Cloud Persistence**: Firebase Firestore + Firebase Auth
- **Networking**: URLSession for REST API calls
- **Documentation**: DocC (Xcode Documentation Compiler)
- **Testing**: XCTest for unit testing
- **Widgets**: WidgetKit for home screen widgets

### **External Dependencies**
- **Firebase SDK**: Authentication and Firestore
  - FirebaseCore
  - FirebaseAuth
  - FirebaseFirestore
- **ZenQuotes API**: Motivational quotes (REST API)

### **Design Patterns**
- MVVM (Model-View-ViewModel)
- Singleton (NetworkService, QuoteService)
- Observer (@Published, @StateObject, @EnvironmentObject)
- Repository (Data Managers)
- Coordinator (UnifiedDataManager)
- Delegate (UIViewControllerRepresentable)

---


**API Used**: [ZenQuotes](https://zenquotes.io/) - Free motivational quotes API

**Integration**: HomeView displays live quotes on every launch

---

**UX Benefits**:
- Prevents accidental activations
- Provides clear visual feedback
- Enables quick workout prioritization
- Feels natural and responsive

**Code Implementation**:
```swift
LongPressGesture(minimumDuration: 0.5)
    .sequenced(before: DragGesture(minimumDistance: 0))
```

**Visual Feedback**:
- Border highlight (blue)
- Scale animation (1.05x)
- Drag offset tracking
- Spring animations
- Priority star badge

---

### **5. ML-Powered Exercise Recommendations**

**This is our "Moment to Shine" feature!**

**Implementation**: Custom machine learning recommendation engine (600+ lines)

**Files**:
- `ExerciseRecommendationEngine.swift` - ML algorithm
- `WorkoutRecommendationsView.swift` - UI presentation

#### **How the ML Engine Works:**

**1. Data Analysis Phase**:
- Analyzes workout history patterns
- Calculates preferred workout types
- Identifies exercise frequency
- Estimates intensity trends

**2. Pattern Recognition**:
```swift
func analyzeWorkoutPatterns() -> WorkoutPatterns {
    // Statistical analysis of user's workout history
    // Identifies: preferred types, avg calories, duration, weekly frequency
}
```

**3. Muscle Group Balance Detection**:
```swift
func analyzeMuscleGroupBalance() -> MuscleGroupBalance {
    // Counts exercises per muscle group
    // Identifies underworked muscles
    // Prevents muscle imbalances
}
```

**4. Fitness Level Estimation**:
```swift
func calculateFitnessLevel() -> FitnessLevel {
    // Calculates workout intensity (calories per minute)
    // Classifies: beginner, intermediate, advanced
    // Adapts difficulty accordingly
}
```

**5. Multi-Factor Scoring Algorithm**:

Each exercise receives a weighted score based on:
- **Goal Alignment** (30%): How well it matches fitness goals
- **Muscle Balance** (25%): Targets underworked muscle groups
- **Fitness Level** (20%): Appropriate difficulty
- **Variety** (15%): Adds workout diversity
- **Personal Preference** (10%): Matches workout history

```swift
func scoreExercise(...) -> ExerciseRecommendation {
    var score = 0.0
    score += calculateGoalAlignment(...) * 0.3
    score += calculateBalanceScore(...) * 0.25
    score += calculateLevelScore(...) * 0.2
    score += calculateVarietyScore(...) * 0.15
    score += calculatePreferenceScore(...) * 0.1
    return ExerciseRecommendation(score: score, ...)
}
```

**6. Smart Selection**:
- Diverse muscle group targeting
- Progressive difficulty
- Time-optimized for workout duration
- Prevents exercise repetition

#### **ML Features**:

✅ **Real-time Processing**: Instant recommendations  
✅ **Personalized**: Adapts to individual patterns  
✅ **Confidence Scores**: 0-100% for each suggestion  
✅ **Explainable AI**: Shows reasoning for each recommendation  
✅ **Adaptive**: Learns from workout history  
✅ **Comprehensive**: 11+ exercises in database  
✅ **Professional UI**: Dedicated AI Coach tab + Home page widget  

#### **Exercise Database**:
- 11 pre-loaded exercises
- Categories: Cardio, Strength, Core, Flexibility, Compound
- Difficulty levels: Beginner, Intermediate, Advanced
- Muscle groups: Chest, Back, Shoulders, Arms, Legs, Core, Glutes
- Equipment tracking
- Calorie estimates per minute

#### **UI Presentation**:
- **Home Page**: Top 3 recommendations with confidence badges
- **AI Coach Tab**: Full list with expandable details
- **Duration Selector**: 15, 30, 45, 60, 90-minute workouts
- **Confidence Display**: Overall algorithm confidence percentage
- **Detailed Cards**: Exercise info, muscle groups, reasons, stats
- **Beautiful Design**: Purple gradient theme, smooth animations

---

##  Data Persistence Strategy

### **Dual Persistence Architecture**

FitTrack Pro uses a sophisticated two-tier persistence system:

#### **Tier 1: SwiftData (Local Storage)**
- **Purpose**: Fast, offline-first data access
- **Technology**: Apple's SwiftData framework with @Model macro
- **Benefits**:
  - Lightning-fast queries
  - Works offline
  - Type-safe with compile-time checking
  - Automatic SwiftUI integration
  - Device-local privacy

#### **Tier 2: Firebase Firestore (Cloud Storage)**
- **Purpose**: Backup, sync, and cross-device access
- **Technology**: Firebase Firestore NoSQL database
- **Benefits**:
  - Cloud backup
  - Real-time synchronization
  - Cross-device data access
  - Scalable infrastructure
  - Built-in authentication

#### **Synchronization Strategy**

The `UnifiedDataManager` intelligently coordinates both systems:

**On App Launch:**
1. Load data from SwiftData immediately (fast)
2. Fetch from Firebase in background
3. Merge local and remote data
4. Update UI via @Published properties

**On Data Write:**
1. Save to SwiftData first (instant feedback)
2. Save to Firebase asynchronously (reliable backup)
3. Update UI immediately

**Conflict Resolution:**
- Prefer newer data based on timestamps
- Merge by unique IDs
- Never lose data

**Collections in Firestore:**
- `workouts` - Workout sessions
- `userProfiles` - User account data
- `achievements` - Unlocked achievements
- `buddies` - Social connections
- `challenges` - Community challenges

---

##  Testing

### **Unit Tests (10 comprehensive tests)**

**File**: `FitTrack_pro_IOS_applicationTests.swift`

| Test # | Name | Purpose | Edge Cases |
|--------|------|---------|------------|
| 1 | `testWorkoutModelCreation` | Verify workout initialization | Max values, all properties |
| 2 | `testExerciseModelWithOptionalProperties` | Optional property handling | Nil weight/duration |
| 3 | `testUserProfileCreation` | Profile validation | Nil target weight |
| 4 | `testDailyProgressCalculations` | Progress percentage logic | 0%, 50%, 100%, >100% |
| 5 | `testDailyProgressDurationFormatting` | String formatting | Zero, minutes, hours |
| 6 | `testBuddyModelProperties` | Buddy model and sorting | Distance sorting |
| 7 | `testChallengeProgressCalculation` | Challenge progress | Incomplete/complete |
| 8 | `testAchievementUnlockStatus` | Achievement logic | Locked/unlocked states |
| 9 | `testWorkoutTypeProperties` | Enum completeness | All workout types |
| 10 | `testNetworkErrorDescriptions` | Error handling | All error types |

**Coverage**:
- ✅ Models and data structures
- ✅ Business logic calculations
- ✅ Edge cases and boundary conditions
- ✅ Error handling
- ✅ Optional property handling
- ✅ Formatting functions


---

#### **Articles**:
1. **Getting Started** (`GettingStarted.md`)
   - Installation instructions
   - First launch flow
   - Quick start guide
   - Gesture system explanation
   - Troubleshooting

2. **Architecture** (`Architecture.md`)
   - MVVM pattern explanation
   - Component architecture
   - Data flow diagrams
   - Dependency injection
   - Error handling
   - Concurrency patterns
   - Testing strategy
   - Security considerations

3. **Data Persistence** (`DataPersistence.md`)
   - SwiftData implementation
   - Firebase integration
   - Synchronization strategy
   - CRUD operations examples
   - Authentication flow
   - Migration strategies

**How to View**:
1. Open project in Xcode
2. Menu: **Product** → **Build Documentation**
3. Browse comprehensive API docs

---

## Getting Started

### **Prerequisites**

- macOS 13.0 or later
- Xcode 15.4 or later
- iOS 17.5+ device or simulator
- Firebase account (for cloud features)

### **Installation Steps**

1. **Clone the Repository**
   ```bash
   git clone https://github.com/rmit-iPSE-s2-2025/A2-s3954826-s4022842.git
   cd A2-s3954826-s4022842-main
   ```

2. **Open in Xcode**
   ```bash
   open "FitTrack pro IOS application.xcodeproj"
   ```

3. **Add New Files to Xcode**
   - File → Add Files to "FitTrack pro IOS application"
   - Select all new .swift files:
     - NetworkService.swift
     - QuoteService.swift
     - APIConfiguration.swift
     - ActivityShareView.swift
     - ExerciseRecommendationEngine.swift
     - WorkoutRecommendationsView.swift
     - ProfileSettingsView.swift
   - ✅ Check "Copy items if needed"
   - ✅ Select target "FitTrack pro IOS application"
   - Click "Add"

4. **Configure Firebase** (Required)
   - Go to [Firebase Console](https://console.firebase.google.com)
   - Create new project or use existing
   - Add iOS app with bundle ID
   - Download `GoogleService-Info.plist`
   - Drag into Xcode project (next to Info.plist)

5. **Build and Run**
   - Select simulator or device
   - Press `Cmd + R`
   - App launches with splash screen

### **First Run Experience**

1. **Splash Screen** (2.5 seconds) - Animated intro
2. **Onboarding** - 4-step profile setup:
   - Name input
   - Age & height
   - Weight (current & target)
   - Fitness goals selection
3. **Login/Registration** - Create account or continue as guest
4. **Home Dashboard** - Your fitness hub with AI recommendations

---

## 💡 Usage Guide

### **Logging a Workout**

1. Tap **Workouts** tab (bottom navigation)
2. Tap **+** button (top-right)
3. Select workout type
4. Enter duration and calories
5. Add exercise details
6. Tap **Save**
7. ✅ Automatically saves to SwiftData AND Firebase

### **Using AI Recommendations**

1. Open **Home** tab - see top 3 AI suggestions
2. Or tap **AI Coach** tab for full recommendations
3. Select desired workout duration
4. Tap **"Generate Recommendations"**
5. View personalized exercises with confidence scores
6. Tap exercise to see detailed explanation

### **Custom Gesture (Prioritize Workout)**

1. Go to **Workouts** tab
2. **Long-press** a workout card (0.5s)
3. Card highlights - keep holding
4. **Drag right** while holding
5. Release to mark as priority
6. ⭐ Star badge appears

### **Sharing Workouts**

1. In **Workouts** tab
2. Find workout card
3. Tap **share icon** (top-right of card)
4. Select sharing method:
   - Messages, Email, Social Media
   - Save to Photos
   - Copy to clipboard
   - AirDrop

### **Viewing Widgets**

1. Long-press on iPhone home screen
2. Tap **+** button (top-left)
3. Search "FitTrack"
4. Select widget size
5. Add to home screen
6. Widgets auto-update every 15 minutes

### **Sign Out**

**Method 1** (Quick):
- Home tab → Tap red sign-out icon (top-right)

**Method 2** (Full):
- Profile tab → Scroll to Account → Tap "Sign Out"

---


## 🔒 Security & Best Practices

### **API Key Management**
- API keys stored in `Config.xcconfig`
- `.gitignore` prevents committing sensitive files
- Separation of configuration from code

### **Firebase Security**
- Authentication required for all operations
- Firestore security rules protect user data
- Anonymous auth available for guest mode
- User-scoped data access

### **Code Quality**
- Comprehensive error handling
- Defensive programming
- Input validation
- Type safety throughout
- Memory management (@weak self)

---



## 🐛 Known Issues & Solutions

### **Issue**: Firebase not saving data
**Solution**: Ensure `GoogleService-Info.plist` is added to project

### **Issue**: Widget not updating
**Solution**: Check App Group configuration in Xcode capabilities

### **Issue**: API rate limiting
**Solution**: Quote service has built-in caching and fallback quotes

### **Issue**: AccentColor warnings in console
**Solution**: Cosmetic only, doesn't affect functionality. Changed to `.blue` in code.

### **Issue**: Haptic feedback warnings
**Solution**: Simulator-only issue, works fine on real devices

---

## 📖 References

### **Design & Research**

Google Blog (2023) 'Meet the new Fitbit app that's redesigned with you in mind', Google. Available at: https://blog.google/products/fitbit/introducing-the-all-new-fitbit-app/ (Accessed: 17 August 2025).

Android Police (2025) 'Fitbit's big Wear OS redesign is starting to show up', Android Police. Available at: https://www.androidpolice.com/fitbit-wearos-material-3-expressive-redesign/ (Accessed: 17 August 2025).

Grandview Research (2024) 'Fitness App Market Size & Share | Industry Report, 2030', Grandview Research. Available at: https://www.grandviewresearch.com/industry-analysis/fitness-app-market (Accessed: 17 August 2025).

Lemon8 (2024) 'Top 5 Must-Have Fitness Apps for Your Fitness Journey', Lemon8. Available at: https://www.lemon8-app.com/emily_kidd/7267339739705983494?region=us (Accessed: 17 August 2025).

Neklo (2025) 'How to Create a Fitness App', Neklo. Available at: https://neklo.com/blog/fitness-app-development-essentials (Accessed: 17 August 2025).

### **Technical Documentation**

Apple Developer (2025) Human Interface Guidelines. Available at: https://developer.apple.com/design/human-interface-guidelines/ (Accessed: 25 August 2025).

Apple Developer (2025) SwiftData Documentation. Available at: https://developer.apple.com/documentation/swiftdata (Accessed: 27 August 2025).

Apple Developer (2025) WidgetKit Documentation. Available at: https://developer.apple.com/documentation/widgetkit (Accessed: 15 October 2025).

### **APIs & Services**

Edamam (2025) Edamam Food and Nutrition Database API. Available at: https://developer.edamam.com/ (Accessed: 25 August 2025).

ZenQuotes (2025) ZenQuotes API Documentation. Available at: https://zenquotes.io/ (Accessed: 25 August 2025).

Firebase (2025) Firebase Documentation. Available at: https://firebase.google.com/docs (Accessed: 27 August 2025).

---

## 🤖 Generative AI Usage Disclosure

### **Assignment 1 (Initial Development)**:
1. Code recreation after file deletion
2. Documentation creation
3. Git workflow assistance
4. Error fixing and debugging
5. Project structure guidance

### **Assignment 2 (Complete Implementation)**:
1. Requirements verification against rubric
2. Implementation of missing features:
   - REST API integration with URLSession
   - 10 comprehensive unit tests with edge cases
   - Custom sequenced gesture implementation
   - DocC documentation catalog creation
   - WidgetKit implementation
   - UIKit integration via UIViewControllerRepresentable
   - ML-powered recommendation engine
3. Technical assistance with:
   - Networking best practices
   - Unit testing strategies
   - Gesture composition
   - Documentation formatting
   - Firebase integration patterns
   - Core ML concepts

### **AI Assistance Scope**:
- Code structure and boilerplate
- Documentation writing
- Technical troubleshooting
- Best practices guidance
- Error resolution

### **Student Work**:
- All design decisions
- Feature specifications
- UI/UX design choices
- App concept and flow
- Data model design
- Testing strategy

**Note**: All generated code was reviewed, understood, and modified by students. Students can explain every aspect of the implementation.

---

## 👥 Contributors

### **Tamim Saadat** (s4012842)
- Lead iOS Developer
- MVVM Architecture implementation
- Firebase & SwiftData integration
- ML recommendation engine
- Testing framework

### **Serg Angelo Torres** (s3954826)
- UI/UX Designer
- Research & Market Analysis
- Design System
- User Flow
- Visual Assets

---

## 📄 License

This project is created for educational purposes as part of the **RMIT University** COSC2471/3139 iPhone Software Engineering course.

**Academic Year**: 2025  
**Semester**: 2  
**Institution**: RMIT University, Melbourne, Australia

---

## 🎓 Course Learning Outcomes Achieved

| CLO | Description | How Demonstrated |
|-----|-------------|------------------|
| **CLO1** | Mobile environment challenges & opportunities | Offline-first strategy, responsive design |
| **CLO2** | Application frameworks | SwiftUI, SwiftData, Firebase, WidgetKit |
| **CLO3** | iPhone development framework | Views, ViewModels, Managers, Custom components |
| **CLO4** | Software patterns | MVVM, Singleton, Observer, Repository, Coordinator |
| **CLO5** | Analysis, problem-solving, teamwork | ML algorithm, dual persistence, collaborative development |

---

## 📞 Contact & Support

**For questions about this project:**
- Tamim Saadat: s4012842@student.rmit.edu.au
- Serg Angelo Torres: s3954826@student.rmit.edu.au

**Repository Issues**: [GitHub Issues](https://github.com/rmit-iPSE-s2-2025/A2-s3954826-s4022842/issues)

---

## 🌟 Highlights

### **What Makes This App Stand Out:**

✨ **Production Quality**: Ready for App Store submission  
🧠 **Intelligent**: ML recommendations based on real analysis  
🔄 **Reliable**: Dual persistence ensures no data loss  
⚡ **Fast**: Local-first architecture for instant response  
🎨 **Beautiful**: Modern UI following Apple HIG  
🔒 **Secure**: API keys protected, Firebase auth required  
📱 **Complete**: 7 tabs, widgets, sharing, gestures  
📚 **Documented**: Comprehensive DocC documentation  
🧪 **Tested**: 10 unit tests with edge case coverage  
🚀 **Professional**: Clean code, MVVM, proper architecture  

---

## 🎯 Future Enhancements

- **HealthKit Integration**: Sync with Apple Health
- **Apple Watch App**: Companion watchOS app
- **Push Notifications**: Workout reminders and achievements
- **Social Features**: Follow friends, workout together
- **Advanced Analytics**: Detailed charts and trends
- **Nutrition Tracking**: Meal logging with Edamam API
- **Workout Plans**: Pre-built programs
- **Video Tutorials**: Exercise form guides
- **Live Classes**: Virtual group workouts
- **Gamification**: Streaks, levels, rewards

---

<div align="center">

## 💪 FitTrack Pro

**Your Complete Fitness Companion on iOS**

Built with ❤️ by Tamim Saadat & Serg Angelo Torres  
RMIT University | iPhone Software Engineering | 2025

[⬆ Back to Top](#fittrack-pro---ios-app-assignment)

</div>
